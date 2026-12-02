"""APP-BE-12: the employee edits their own contact block; restored afterwards."""
import pytest

from pages.screens import HomePage, OnboardingPage

FIELDS = ["phone", "addressLine1", "addressLine2", "city", "state", "country", "postalCode",
          "emergencyName", "emergencyRelationship", "emergencyPhone"]


@pytest.fixture
def original_contact(api):
    status, me = api.get("/employees/me")
    assert status == 200, me
    contact = {f: me["data"].get(f) for f in FIELDS}
    # Probe with the same values (no change): 404 = not deployed yet.
    status, body = api.put("/employees/me/contact", contact)
    if status in (403, 404):
        pytest.skip(f"APP-BE-12: PUT /employees/me/contact -> {status} {body.get('code') if body else ''}")
    yield contact
    api.put("/employees/me/contact", contact)


def test_edit_emergency_contact(driver, credentials, api, original_contact):
    OnboardingPage(driver).go_to_login().login(*credentials)
    home = HomePage(driver)
    assert home.is_open()

    page = home.open_profile().open_edit_contact()
    page.set("emergencyName", "Appium Mom")
    page.set("emergencyPhone", "0944555666")
    page.save()

    assert home.is_shown("profile_name"), "saving returns to Profile"
    _, me = api.get("/employees/me")
    assert me["data"]["emergencyName"] == "Appium Mom"
    assert me["data"]["emergencyPhone"] == "0944555666"
    assert me["data"]["phone"] == original_contact["phone"], "other fields untouched"
    assert me["data"]["fullName"] == "APP TEST Nguyễn Văn Nam"


def test_edit_rejects_invalid_phone(driver, credentials, api, original_contact):
    OnboardingPage(driver).go_to_login().login(*credentials)
    home = HomePage(driver)
    assert home.is_open()

    page = home.open_profile().open_edit_contact()
    page.set("phone", "abc")
    page.save()

    assert page.is_shown(page.SAVE, timeout=3), "client validation keeps the form open"
    _, me = api.get("/employees/me")
    assert me["data"]["phone"] == original_contact["phone"]
