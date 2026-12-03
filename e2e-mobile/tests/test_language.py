"""Language setting: the emulator runs in English; choosing Vietnamese applies
at once and survives a restart."""
from pages.screens import HomePage, OnboardingPage


def _tab_label(home: HomePage) -> str:
    return home.all_text("nav_home")


def test_choose_vietnamese_applies_and_persists(driver, credentials):
    OnboardingPage(driver).go_to_login().login(*credentials)
    home = HomePage(driver)
    assert home.is_open()
    assert "Home" in _tab_label(home), "device language (English) before choosing"

    home.open_profile()
    home.tap("profile_language")
    home.tap("language_vi")
    driver.back()
    assert home.wait().until(lambda _: "Trang chủ" in _tab_label(home))

    driver.terminate_app("com.specom.hrm")
    driver.activate_app("com.specom.hrm")
    assert home.is_open(60)
    assert "Trang chủ" in _tab_label(home), "the choice is kept between launches"
