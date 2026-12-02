"""Phase B: today's shift, clock in by sliding, leave balances, month report.

Clock-in writes a real record for today on the backend (once per day): the
test accepts an account that already clocked in today.
"""
import re

import pytest

from pages.screens import HomePage, OnboardingPage


@pytest.fixture
def home(driver, credentials) -> HomePage:
    user, password = credentials
    OnboardingPage(driver).go_to_login().login(user, password)
    page = HomePage(driver)
    assert page.is_open()
    page.el(page.SHIFT)
    return page


def test_home_shows_shift_and_leave_balances(home):
    assert "08:00 – 17:00" in home.shift_text()
    leave = home.leave_text()
    assert "DEMO Phép năm" in leave, leave
    assert re.search(r"\d+/\d+", leave), leave


def test_check_in_by_sliding(home):
    if home.check_in_time() == "--:--":
        home.check_in()
        # The time comes back from the server once the punch is accepted.
        home.wait().until(lambda _: home.check_in_time() != "--:--")
    assert re.fullmatch(r"\d\d:\d\d", home.check_in_time()), home.check_in_time()


def test_report_opens_on_the_current_month(home):
    report = home.open_report()
    state = report.wait_loaded()
    assert re.search(r"\d+", report.month_title())
    # /attendance/me/records (APP-BE-03) exists in terp-be source; until it is
    # deployed the screen must show the backend error with a retry, not crash.
    assert state in ("summary", "error")
