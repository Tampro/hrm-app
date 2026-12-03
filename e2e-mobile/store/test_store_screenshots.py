"""Store screenshots (Google Play / App Store), one set per app language.

Not part of the regular suite (pytest.ini only collects tests/). Run:
    cd e2e-mobile && python -m pytest store -s
Output: ../store/screenshots/<lang>/NN_<screen>.png (portrait, device size).
Uses the test account from .env like the other e2e tests.
"""
import pathlib

import pytest

from pages.screens import HomePage, OnboardingPage

OUT = pathlib.Path(__file__).resolve().parents[2] / "store" / "screenshots"
NAV_HOME, NAV_ACTIVITY, NAV_REPORT, NAV_PROFILE = "nav_home", "nav_activity", "nav_report", "nav_profile"


def _shot(driver, lang: str, name: str) -> None:
    folder = OUT / lang
    folder.mkdir(parents=True, exist_ok=True)
    driver.get_screenshot_as_file(str(folder / f"{name}.png"))


def _settle(page, test_id: str, timeout: float = 30) -> None:
    """Wait for a marker of loaded content, then let animations finish."""
    page.is_shown(test_id, timeout)
    page.wait(3).until(lambda _: True)
    import time
    time.sleep(1.5)


@pytest.fixture(scope="module", autouse=True)
def clean_status_bar():
    """Android SystemUI demo mode: fixed 09:41 clock, full battery and signal,
    no notification icons (store screenshots should not show debug icons)."""
    import subprocess

    def demo(*extras):
        subprocess.run(["adb", "shell", "am", "broadcast", "-a", "com.android.systemui.demo", *extras],
                       capture_output=True)

    subprocess.run(["adb", "shell", "settings", "put", "global", "sysui_demo_allowed", "1"], capture_output=True)
    demo("-e", "command", "enter")
    demo("-e", "command", "clock", "-e", "hhmm", "0941")
    demo("-e", "command", "battery", "-e", "level", "100", "-e", "plugged", "false")
    demo("-e", "command", "network", "-e", "wifi", "show", "-e", "level", "4")
    demo("-e", "command", "network", "-e", "mobile", "show", "-e", "level", "4", "-e", "datatype", "none")
    demo("-e", "command", "notifications", "-e", "visible", "false")
    yield
    demo("-e", "command", "exit")


@pytest.mark.parametrize("lang", ["vi", "en", "ko"])
def test_store_screenshots(driver, credentials, lang):
    OnboardingPage(driver).go_to_login().login(*credentials)
    home = HomePage(driver)
    assert home.is_open(60)

    # Language first, so every screen is captured in it.
    home.open_profile()
    home.tap("profile_language")
    home.tap(f"language_{lang}")
    driver.back()
    home.tap(NAV_HOME)

    _settle(home, home.LEAVE_BALANCES)
    _shot(driver, lang, "01_home")

    home.tap(NAV_REPORT)
    _settle(home, "report_summary")
    _shot(driver, lang, "02_attendance")

    home.tap(NAV_ACTIVITY)
    _settle(home, "nav_activity", 10)
    _shot(driver, lang, "03_leave")

    home.tap(NAV_HOME)
    home.tap("home_bell")
    _settle(home, "tab_notifications")
    _shot(driver, lang, "04_notifications")
    driver.back()

    home.tap("home_ai")
    _settle(home, "ai_privacy_note")
    _shot(driver, lang, "05_ai_assistant")
    driver.back()

    profile = home.open_profile()
    payslips = profile.open_payslips()
    first = payslips.first_item_or_empty()
    if first != "empty":
        first.click()
        _settle(home, payslips.NET_PAY)
        _shot(driver, lang, "06_payslip")
        driver.back()
    driver.back()

    home.tap(NAV_PROFILE)
    _settle(home, "profile_name")
    _shot(driver, lang, "07_profile")
