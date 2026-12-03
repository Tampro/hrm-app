"""APP-BE-13 / APP-BE-09: the employee registers overtime, the manager decides.

Two accounts on one device: employee (APP_TEST_*) and their manager
(APP_MANAGER_*, the employee's reportsTo). Decisions are checked through the API.
"""
import datetime as dt
import time

import pytest

from pages.screens import HomePage, OnboardingPage


def _login(driver, creds) -> HomePage:
    OnboardingPage(driver).go_to_login().login(*creds)
    home = HomePage(driver)
    assert home.is_open()
    return home


def _future_weekday(days: int) -> str:
    d = dt.date.today() + dt.timedelta(days=days)
    while d.weekday() >= 5:
        d += dt.timedelta(days=1)
    return d.isoformat()


def test_overtime_registered_by_employee_then_approved_by_manager(
        driver, credentials, manager_credentials, api, manager_api):
    rates = api.require("/attendance/me/overtime/rates", "APP-BE-13 overtime rates")
    if not rates:
        pytest.skip("HR has not created an overtime rate")
    work_date = _future_weekday(9)

    # Leftovers of an earlier failed run would make the count below ambiguous.
    _, pending = api.get("/attendance/me/overtime/requests?status=PENDING")
    for r in pending["data"]["content"]:
        if r["workDate"] == work_date:
            api.delete(f"/attendance/me/overtime/requests/{r['id']}")

    home = _login(driver, credentials)
    home.open_overtime().register(work_date, "2,5", "Appium e2e - release night")
    created, mine = [], None
    for _ in range(10):  # the submit is async: poll instead of reading once
        _, mine = api.get("/attendance/me/overtime/requests?status=PENDING")
        created = [r for r in mine["data"]["content"] if r["workDate"] == work_date]
        if created:
            break
        time.sleep(1)
    if not created:
        driver.get_screenshot_as_file("reports/overtime_submit_failed.png")
    assert len(created) == 1 and created[0]["plannedHours"] == 2.5, mine
    request_id = created[0]["id"]

    try:
        driver.back()
        home.open_profile().logout()
        approvals = _login(driver, manager_credentials).open_approvals()
        approvals.open_overtime_tab()
        approvals.decide(request_id, approve=True, comments="OK from Appium")
        approvals.wait().until(lambda _: next(
            r for r in api.get("/attendance/me/overtime/requests")[1]["data"]["content"] if r["id"] == request_id
        )["status"] == "APPROVED")
        decided = next(r for r in api.get("/attendance/me/overtime/requests")[1]["data"]["content"] if r["id"] == request_id)
        assert decided["managerComments"] == "OK from Appium"
    finally:
        api.delete(f"/attendance/me/overtime/requests/{request_id}")  # no-op once decided


def test_manager_rejects_a_leave_request(driver, credentials, manager_credentials, api, manager_api):
    manager_api.require("/attendance/team/leave/applications", "APP-BE-09 team leave")
    day = _future_weekday(16)
    status, created = api.post("/attendance/me/leave/applications",
                               {"leaveTypeId": 1, "startDate": day, "endDate": day, "reason": "Appium e2e - team"})
    assert status == 200, created
    leave_id = created["data"]["id"]
    try:
        approvals = _login(driver, manager_credentials).open_approvals()
        approvals.open_leave_tab()
        approvals.decide(leave_id, approve=False, comments="Busy week")
        approvals.wait().until(lambda _: next(
            a for a in api.get("/attendance/me/leave/applications")[1]["data"]["content"] if a["id"] == leave_id
        )["status"] == "REJECTED")
    finally:
        api.delete(f"/attendance/me/leave/applications/{leave_id}")  # no-op once decided
