"""Self-service requests through the UI; checked and cleaned up through the API.

Each test skips, with the reason, while the backend endpoint is not deployed
or the permission is not seeded (403/404), so the suite can be re-run as soon
as terp-be is redeployed.
"""
import datetime as dt
import re

import pytest

from pages.screens import HomePage, OnboardingPage

TODAY = dt.date.today().isoformat()


@pytest.fixture
def home(driver, credentials) -> HomePage:
    OnboardingPage(driver).go_to_login().login(*credentials)
    page = HomePage(driver)
    assert page.is_open()
    return page


def _next_weekday(days_ahead: int) -> str:
    day = dt.date.today() + dt.timedelta(days=days_ahead)
    while day.weekday() >= 5:
        day += dt.timedelta(days=1)
    return day.isoformat()


def _pending_corrections_today(api) -> list:
    _, body = api.get("/attendance/me/regularizations?status=PENDING")
    return [r for r in body["data"]["content"] if r["date"] == TODAY]


def test_correction_request_and_cancel(home, api):
    month = api.require("/attendance/me/records", "APP-BE-03 my records")
    today = next((d for d in month["days"] if d["date"] == TODAY and d["recordId"]), None)
    if today is None:
        pytest.skip("no attendance record today to correct (run test_attendance first)")
    if today["hasRegularization"]:
        pytest.skip("today already has a correction request")

    report = home.open_report()
    assert report.wait_loaded() == "summary"
    report.regularize(TODAY, "08:00", "Appium e2e - forgot to clock in")

    assert report.has_pending_request(TODAY), "the request must appear under My requests"
    mine = _pending_corrections_today(api)
    assert len(mine) == 1 and mine[0]["requestedClockIn"].startswith("08:00"), mine

    report.cancel_request(TODAY)
    report.wait().until(lambda _: not _pending_corrections_today(api))


def test_apply_leave_then_cleanup(home, api):
    api.require("/attendance/me/leave/types", "APP-BE-01 leave types (needs LEAVE_SELF)")
    start = _next_weekday(14)

    form = home.open_apply_leave()
    form.fill(start, start, "Appium e2e - leave request")
    form.submit()

    assert home.is_open(), "a sent request returns to Home"
    _, body = api.get("/attendance/me/leave/applications?status=PENDING")
    created = [a for a in body["data"]["content"] if a["startDate"] == start]
    assert len(created) == 1, body
    assert api.delete(f"/attendance/me/leave/applications/{created[0]['id']}")[0] == 200


def test_apply_leave_blocks_end_before_start(home, api):
    api.require("/attendance/me/leave/types", "APP-BE-01 leave types (needs LEAVE_SELF)")
    form = home.open_apply_leave()
    form.fill("2026-12-23", "2026-12-21", "wrong order")
    form.submit()
    # Client-side validation: the form stays open, nothing is sent.
    assert form.is_shown(form.SUBMIT, timeout=3)


def test_payslips_list_and_detail(home, api):
    api.require("/payroll/me/payslips", "APP-BE-04 payslips (needs PAYROLL_SELF)")
    payslips = home.open_profile().open_payslips()
    first = payslips.first_item_or_empty()
    if first == "empty":
        return
    first.click()
    assert re.search(r"\d", payslips.text_of(payslips.NET_PAY))


def test_apply_leave_offers_an_attachment(home, api):
    """The picker itself is Android system UI; the upload is covered by unit tests and the API."""
    api.require("/attendance/me/leave/types", "leave types")
    form = home.open_apply_leave()
    assert form.is_shown(form.ATTACH)
