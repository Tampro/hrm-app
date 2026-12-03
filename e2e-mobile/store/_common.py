"""Shared helpers for the store data scripts: read hrm-app/.env, call the ERP API.

Never prints secrets (passwords, tokens)."""
from __future__ import annotations

import json
import os
import pathlib
import sys
import time
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[2]  # hrm-app/
ENV_FILE = ROOT / ".env"
BASE = os.environ.get("API_BASE_URL", "http://localhost:18080/api/v1").rstrip("/")

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")


def load_env() -> dict[str, str]:
    env: dict[str, str] = {}
    if ENV_FILE.exists():
        for line in ENV_FILE.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            env[k.strip()] = v.strip()
    for k, v in os.environ.items():
        env.setdefault(k, v)
    return env


def pick(env: dict[str, str], *keys: str) -> str:
    for k in keys:
        if env.get(k):
            return env[k]
    sys.exit(f"Missing credential in {ENV_FILE}: looked for keys {', '.join(keys)}")


class ApiError(Exception):
    def __init__(self, status, code, message, path):
        super().__init__(f"{path} -> HTTP {status} {code}: {message}")
        self.status, self.code, self.message, self.path = status, code, message, path


class Api:
    def __init__(self, token: str | None = None):
        self.token = token

    def call(self, method: str, path: str, body=None, raw: bool = False):
        headers = {"Content-Type": "application/json", "Accept-Language": "vi"}
        if self.token:
            headers["Authorization"] = "Bearer " + self.token
        data = json.dumps(body).encode() if body is not None else None
        for attempt in range(6):
            req = urllib.request.Request(BASE + path, method=method, data=data, headers=headers)
            try:
                with urllib.request.urlopen(req, timeout=60) as r:
                    status, text = r.status, r.read()
            except urllib.error.HTTPError as e:
                status, text = e.code, e.read()
            try:
                payload = json.loads(text) if text else {}
            except ValueError:
                payload = {"result": False, "code": "NON_JSON", "message": text[:200].decode(errors="replace")}
            if isinstance(payload, dict) and payload.get("code") == "COMMON_006":  # rate limited
                time.sleep(15 * (attempt + 1))
                continue
            break
        if raw:
            return status, payload
        if status >= 400 or (isinstance(payload, dict) and payload.get("result") is False):
            raise ApiError(status, payload.get("code"), payload.get("message"), f"{method} {path}")
        return payload.get("data") if isinstance(payload, dict) and "data" in payload else payload

    get = lambda self, p: self.call("GET", p)
    post = lambda self, p, b=None: self.call("POST", p, b if b is not None else {})
    put = lambda self, p, b=None: self.call("PUT", p, b if b is not None else {})


def login(username: str, password: str) -> Api:
    data = Api().call("POST", "/auth/login", {"username": username, "password": password})
    token = (data or {}).get("accessToken")
    if not token:
        sys.exit(f"Login for '{username}' returned no access token (keys: {sorted((data or {}).keys())})")
    return Api(token)


def items(data):
    """Unwrap a page ({content: [...]}) or a plain list."""
    if isinstance(data, dict):
        return data.get("content") or []
    return data or []


def get_all(api: Api, path: str, size: int = 200) -> list:
    sep = "&" if "?" in path else "?"
    out, page = [], 0
    while True:
        data = api.get(f"{path}{sep}page={page}&size={size}")
        out += items(data)
        if not isinstance(data, dict) or data.get("last", True):
            return out
        page += 1


def admin_api(env: dict[str, str]) -> Api:
    user = pick(env, "COMPANY_ADMIN_USER", "COMPANY_ADMIN_USERNAME")
    pw = pick(env, "COMPANY_ADMIN_PASSWORD", "COMPANY_ADMIN_PASS")
    return login(user, pw)
