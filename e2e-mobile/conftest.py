"""Appium (UiAutomator2) fixtures for the HRM Flutter app.

Needs: an Android emulator/device (`adb devices`), an Appium server on
APPIUM_URL, the ERP gateway on :18080 and a test account (see README).
"""
import json
import os
import pathlib
import shutil
import subprocess
import urllib.error
import urllib.request

import pytest
from appium import webdriver
from appium.options.android import UiAutomator2Options

ROOT = pathlib.Path(__file__).resolve().parent.parent
ARTIFACTS = pathlib.Path(__file__).resolve().parent / "artifacts"
PACKAGE = "com.specom.hrm"


def _load_dotenv() -> None:
    """Fill missing env vars from hrm-app/.env (KEY=VALUE lines)."""
    env_file = ROOT / ".env"
    if not env_file.exists():
        return
    for line in env_file.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip())


_load_dotenv()


@pytest.fixture(scope="session", autouse=True)
def device_without_autofill():
    """Android's "Save password to Google Password Manager?" sheet covers the
    app after login. Turn the autofill service off for the run, then restore."""
    adb = shutil.which("adb") or str(
        pathlib.Path(os.environ.get("ANDROID_HOME", pathlib.Path.home() / "AppData/Local/Android/Sdk"))
        / "platform-tools" / "adb"
    )
    serial = ["-s", os.environ["ANDROID_UDID"]] if os.environ.get("ANDROID_UDID") else []

    def shell(*args):
        return subprocess.run([adb, *serial, "shell", *args], capture_output=True, text=True).stdout.strip()

    # A fixed GPS position for clock-in/out (HCMC); emulator only.
    subprocess.run([adb, *serial, "emu", "geo", "fix", "106.7009", "10.7769"], capture_output=True)
    before = shell("settings", "get", "secure", "autofill_service")
    shell("settings", "put", "secure", "autofill_service", "null")
    yield
    if before and before != "null":
        shell("settings", "put", "secure", "autofill_service", before)


@pytest.fixture(scope="session")
def credentials():
    user = os.environ.get("APP_TEST_USER")
    password = os.environ.get("APP_TEST_PASSWORD")
    if not user or not password:
        pytest.skip("APP_TEST_USER / APP_TEST_PASSWORD are not set (env or .env)")
    return user, password


def _options(no_reset: bool) -> UiAutomator2Options:
    apk = os.environ.get("APP_APK", str(ROOT / "build/app/outputs/flutter-apk/app-debug.apk"))
    caps = {
        "platformName": "Android",
        "appium:automationName": "UiAutomator2",
        "appium:appPackage": PACKAGE,
        "appium:appActivity": ".MainActivity",
        "appium:noReset": no_reset,
        "appium:newCommandTimeout": 120,
        # Flutter text fields: let send_keys type into the focused EditText.
        "appium:hideKeyboard": True,
        # Flutter resource-ids have no "com.specom.hrm:id/" prefix: find them as-is.
        "appium:disableIdLocatorAutocompletion": True,
        # A busy emulator can take >20 s (default) to answer `dumpsys window`.
        "appium:adbExecTimeout": 60000,
        # Cold or busy emulators (Docker stack on the same machine) need more time.
        "appium:uiautomator2ServerInstallTimeout": 120000,
        "appium:uiautomator2ServerLaunchTimeout": 120000,
        "appium:androidInstallTimeout": 180000,
        # Location for clock-in GPS (APP-BE-06): no runtime permission dialog.
        "appium:autoGrantPermissions": True,
    }
    if os.environ.get("APP_INSTALL", "1") == "1" and pathlib.Path(apk).exists():
        caps["appium:app"] = apk
        # Debug builds keep versionCode 1: without this, a rebuilt APK is not reinstalled.
        caps["appium:enforceAppInstall"] = True
    if os.environ.get("ANDROID_UDID"):
        caps["appium:udid"] = os.environ["ANDROID_UDID"]
    return UiAutomator2Options().load_capabilities(caps)


@pytest.fixture
def driver(request):
    """Fresh install state (app data cleared) for every test."""
    url = os.environ.get("APPIUM_URL", "http://127.0.0.1:4723")
    drv = webdriver.Remote(url, options=_options(no_reset=False))
    yield drv
    _save_failure_artifacts(request, drv)
    drv.quit()


def _save_failure_artifacts(request, drv) -> None:
    report = getattr(request.node, "rep_call", None)
    if report is None or not report.failed:
        return
    ARTIFACTS.mkdir(exist_ok=True)
    name = request.node.name
    drv.save_screenshot(str(ARTIFACTS / f"{name}.png"))
    (ARTIFACTS / f"{name}.xml").write_text(drv.page_source, encoding="utf-8")


@pytest.hookimpl(hookwrapper=True)
def pytest_runtest_makereport(item, call):
    outcome = yield
    report = outcome.get_result()
    setattr(item, f"rep_{report.when}", report)


GATEWAY = os.environ.get("GATEWAY_URL", "http://localhost:18080/api/v1")


def _call(method, path, body=None, token=None):
    request = urllib.request.Request(
        GATEWAY + path,
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Content-Type": "application/json", **({"Authorization": f"Bearer {token}"} if token else {})},
    )
    try:
        with urllib.request.urlopen(request, timeout=15) as response:
            return response.status, json.loads(response.read() or b"null")
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read() or b"null")


@pytest.fixture(scope="session")
def manager_credentials():
    user = os.environ.get("APP_MANAGER_USER")
    password = os.environ.get("APP_MANAGER_PASSWORD")
    if not user or not password:
        pytest.skip("APP_MANAGER_USER / APP_MANAGER_PASSWORD are not set (manager of the test employee)")
    return user, password


@pytest.fixture(scope="session")
def manager_api(manager_credentials):
    return _make_api(manager_credentials)


@pytest.fixture(scope="session")
def api(credentials):
    return _make_api(credentials)


def _make_api(credentials):
    """Direct gateway access as a user, for preconditions and cleanup only
    (the behaviour under test always goes through the UI)."""
    import time
    # 503/504 COMMON_007 = an upstream still starting (e.g. right after a deploy): retry a few times.
    for attempt in range(6):
        status, body = _call("POST", "/auth/login", {"username": credentials[0], "password": credentials[1]})
        if status not in (503, 504):
            break
        time.sleep(10)
    assert status == 200, body
    token = body["data"]["accessToken"]

    class Api:
        def get(self, path):
            return _call("GET", path, token=token)

        def delete(self, path):
            return _call("DELETE", path, token=token)

        def put(self, path, body):
            return _call("PUT", path, body, token=token)

        def post(self, path, body):
            return _call("POST", path, body, token=token)

        def require(self, path, what):
            """Skip when the backend does not serve the path yet (not deployed / permission not seeded)."""
            status, body = self.get(path)
            if status in (403, 404):
                code = body.get("code") if isinstance(body, dict) else ""
                pytest.skip(f"{what}: GET {path} -> {status} {code} (backend not deployed or permission not seeded)")
            return body["data"]

    return Api()
