"""Phase A: log in, session restore, profile from the API, log out.

Expected profile values come from the backend test employee (EMP000022);
override with APP_TEST_NAME / APP_TEST_DESIGNATION for another account.
"""
import os

import pytest

from pages.screens import HomePage, LoginPage, OnboardingPage

EXPECTED_NAME = os.environ.get("APP_TEST_NAME", "APP TEST Nguyễn Văn Nam")
EXPECTED_DESIGNATION = os.environ.get("APP_TEST_DESIGNATION", "Kế toán viên")


def open_login(driver) -> LoginPage:
    onboarding = OnboardingPage(driver)
    assert onboarding.is_open(), "first launch must show onboarding"
    login = onboarding.go_to_login()
    assert login.is_open()
    return login


def test_wrong_password_shows_backend_error(driver, credentials):
    user, _ = credentials
    login = open_login(driver)

    login.login(user, "wrong-password-123")

    # AUTH_001, translated by the backend from the device language.
    message = login.snackbar_text().lower()
    assert any(word in message for word in ("không đúng", "incorrect", "올바르지")), message
    assert login.is_open(timeout=2), "must stay on the login screen"


def test_login_shows_my_profile_and_logout(driver, credentials):
    user, password = credentials
    open_login(driver).login(user, password)

    home = HomePage(driver)
    assert home.is_open(), "login must land on Home"
    assert home.user_name() == EXPECTED_NAME
    assert home.user_subtitle() == EXPECTED_DESIGNATION

    profile = home.open_profile()
    assert profile.name() == EXPECTED_NAME
    assert profile.designation() == EXPECTED_DESIGNATION

    login = profile.logout()
    assert login.is_open(), "logout must return to the login screen"


def test_session_survives_app_restart(driver, credentials):
    user, password = credentials
    open_login(driver).login(user, password)
    assert HomePage(driver).is_open()

    driver.terminate_app("com.specom.hrm")
    driver.activate_app("com.specom.hrm")

    home = HomePage(driver)
    assert home.is_open(), "stored session must skip onboarding and login"
    assert home.user_name() == EXPECTED_NAME


def test_forgot_password_sends_a_code_and_rejects_a_wrong_one(driver):
    """APP-BE-10/19: email -> code step; a wrong code is refused by the server
    (AUTH_018) and the page stays. Uses an address with no account, so no email
    is sent and no password changes."""
    from conftest import _call
    status, _ = _call("POST", "/auth/forgot-password-otp", {"email": "nobody@example.invalid"})
    if status == 401:
        pytest.skip("gateway still requires a token for forgot-password-otp (APP-BE-19 not deployed)")
    page = open_login(driver).open_forgot_password()
    assert page.request_code("nobody@example.invalid"), "the code step must open"
    page.reset("000000", "NewPass#2026x")
    assert page.is_shown(page.CODE, 5), "a wrong code keeps the user on the page"
