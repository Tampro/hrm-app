"""Appium (UiAutomator2) fixtures for the HRM Flutter app.

Needs: an Android emulator/device (`adb devices`), an Appium server on
APPIUM_URL, the ERP gateway on :18080 and a test account (see README).
"""
import os
import pathlib
import shutil
import subprocess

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
