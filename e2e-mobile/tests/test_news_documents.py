"""Phase C: notification feed, company news, my documents and letters."""
from pages.screens import HomePage, OnboardingPage

import pytest


@pytest.fixture
def home(driver, credentials) -> HomePage:
    OnboardingPage(driver).go_to_login().login(*credentials)
    page = HomePage(driver)
    assert page.is_open()
    return page


def test_feed_and_company_news(home, api):
    news = api.require("/org/announcements/my", "company news")["content"]
    _, feed = api.get("/notifications/me")

    page = home.open_notifications()
    first = page.feed_loaded()
    assert (first == "empty") == (feed["data"]["totalElements"] == 0)

    if not news:
        pytest.skip("no announcement reaches the test employee")
    content = page.open_news(news[0]["id"])
    expected = (news[0].get("contentPreview") or "")[:20]
    assert expected and expected in content, content


def test_my_documents_and_letters(home, api):
    docs = api.require("/employees/me/documents", "APP-BE-05 my documents")
    page = home.open_profile().open_my_documents()
    for letter in ("JOINING_LETTER", "EXPERIENCE_CERTIFICATE", "NOC"):
        assert page.letter_shown(letter), letter
    loaded = page.documents_loaded()
    assert (loaded == "empty") == (len(docs) == 0)


def test_next_holiday_on_home(home, api):
    import datetime as dt
    today = dt.date.today()
    holidays = api.require(
        f"/org/me/holidays?from={today.isoformat()}&to={(today + dt.timedelta(days=365)).isoformat()}",
        "APP-BE-15 my holidays",
    )
    upcoming = sorted((h for h in holidays if h["endDate"] >= today.isoformat()), key=lambda h: h["startDate"])
    if not upcoming:
        assert not home.is_shown("home_next_holiday", timeout=5)
        return
    assert upcoming[0]["name"] in home.all_text("home_next_holiday")
