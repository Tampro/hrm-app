"""Specom AI knowledge assistant (handoff §9): ask a question, get an answer or
a clean error. Specom AI itself was failing upstream on 2026-12-03 (AIC_004),
so both outcomes pass as long as the app shows them properly."""
from pages.screens import AiChatPage, HomePage, OnboardingPage


def test_ask_the_assistant(driver, credentials):
    OnboardingPage(driver).go_to_login().login(*credentials)
    home = HomePage(driver)
    assert home.is_open() and home.is_shown("home_shift", 90)
    home.tap("home_ai")

    chat = AiChatPage(driver)
    assert chat.text_of(chat.NOTE), "the privacy note is required under the input"
    chat.ask("Quy trình xin nghỉ phép năm như thế nào?")

    assert "Quy trình xin nghỉ phép năm" in chat.text_of("ai_message_0")
    outcome = chat.wait_reply(1)
    if outcome == "error":
        assert chat.all_text("ai_error_1"), "the backend message is shown"
    else:
        assert len(chat.all_text("ai_message_1")) > 10
