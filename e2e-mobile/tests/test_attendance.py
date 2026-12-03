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
    assert "Phép năm" in leave, leave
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
    # /attendance/me/records (APP-BE-03) is deployed: the month must load.
    assert state == "summary"


def test_report_shows_todays_clock_in_method(home, api):
    """APP-BE-06: the month list has no location yet (APP-BE-22), so the app
    takes today's from /attendance/me/today."""
    _, today = api.get("/attendance/me/today")
    record = today["data"]["record"]
    if not record or not record.get("clockInLocation"):
        pytest.skip("no clock-in location recorded today (attendance-service before daa5d40, or not clocked in)")
    report = home.open_report()
    assert report.wait_loaded() == "summary"
    text = report.location_text(today["data"]["date"])
    assert text, "today's row must show how I clocked in"
    method = record["clockInLocation"]["method"]
    assert ("GPS" in text) == (method == "GPS"), text


def test_break_start_and_end(home, api):
    _, today = api.get("/attendance/me/today")
    record = today["data"]["record"]
    if not record or not record["clockIn"] or record["clockOut"]:
        pytest.skip("break needs an open clock-in today (the test employee is not clocked in, or already out)")
    on_break = record.get("breakStart") is not None
    home.toggle_break()
    home.wait().until(lambda _: (api.get("/attendance/me/today")[1]["data"]["record"].get("breakStart") is not None) != on_break)
    home.toggle_break()  # back to the original state
    home.wait().until(lambda _: (api.get("/attendance/me/today")[1]["data"]["record"].get("breakStart") is not None) == on_break)
