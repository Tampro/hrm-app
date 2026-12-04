"""Page objects of the HRM app. One class per screen; ids from test_ids.dart."""
from .base import BasePage


class OnboardingPage(BasePage):
    SIGN_IN = "onboarding_sign_in"

    def is_open(self) -> bool:
        # First launch after a reinstall (Firebase init, cold emulator) can take a while.
        return self.is_shown(self.SIGN_IN, timeout=90)

    def go_to_login(self) -> "LoginPage":
        """Onboarding on first launch; after a logout the app opens Login directly."""
        login = LoginPage(self.driver)
        self.wait(90).until(lambda _: self.is_shown(self.SIGN_IN, 1) or login.is_open(1))
        if self.is_shown(self.SIGN_IN, 1):
            self.tap(self.SIGN_IN)
        return login


class LoginPage(BasePage):
    USERNAME = "login_username"
    PASSWORD = "login_password"
    SUBMIT = "login_submit"
    FORGOT = "login_forgot"

    def is_open(self, timeout: float = 20) -> bool:
        return self.is_shown(self.SUBMIT, timeout)

    def open_forgot_password(self) -> "ForgotPasswordPage":
        self.tap(self.FORGOT)
        return ForgotPasswordPage(self.driver)

    def login(self, username: str, password: str) -> None:
        self.type(self.USERNAME, username)
        self.type(self.PASSWORD, password)
        # hide_keyboard() fails on Flutter text fields ("cannot be hidden");
        # the button stays reachable inside the scroll view, so just tap it.
        self.tap(self.SUBMIT)


class ForgotPasswordPage(BasePage):
    """Forgot password with an emailed 6-digit code (APP-BE-10)."""
    EMAIL = "forgot_email"
    SEND = "forgot_send"
    CODE = "forgot_code"
    NEW_PASSWORD = "forgot_new_password"
    CONFIRM_PASSWORD = "forgot_confirm_password"
    RESET = "forgot_reset"
    RESEND = "forgot_resend"

    def request_code(self, email: str) -> bool:
        """True when the code step opened (the server always answers 200)."""
        self.type(self.EMAIL, email)
        self.tap(self.SEND)
        return self.is_shown(self.CODE, 20)

    def reset(self, code: str, new_password: str) -> None:
        self.type(self.CODE, code)
        self.type(self.NEW_PASSWORD, new_password)
        self.type(self.CONFIRM_PASSWORD, new_password)
        self.tap(self.RESET)


class HomePage(BasePage):
    USER_NAME = "home_user_name"
    USER_SUBTITLE = "home_user_subtitle"
    NAV_PROFILE = "nav_profile"
    NAV_REPORT = "nav_report"
    SHIFT = "home_shift"
    CHECK_IN_TIME = "home_check_in_time"
    CHECK_OUT_TIME = "home_check_out_time"
    CHECK_IN_SLIDER = "home_check_in_slider"
    CHECK_OUT_SLIDER = "home_check_out_slider"
    LEAVE_BALANCES = "home_leave_balances"
    APPLY_LEAVE = "home_apply_leave"

    def shift_text(self) -> str:
        return self.all_text(self.SHIFT)

    def check_in_time(self) -> str:
        return self.text_of(self.CHECK_IN_TIME)

    def leave_text(self) -> str:
        return self.all_text(self.LEAVE_BALANCES)

    def slide(self, test_id: str) -> None:
        """ActionSlider: drag the knob from the left edge to the right edge."""
        rect = self.el(test_id).rect
        y = rect["y"] + rect["height"] // 2
        self.driver.swipe(rect["x"] + 25, y, rect["x"] + rect["width"] - 8, y, 600)

    def check_in(self) -> None:
        self.slide(self.CHECK_IN_SLIDER)

    BREAK = "home_break"
    BREAK_BUTTON = "home_break_button"

    def toggle_break(self) -> None:
        self.tap(self.BREAK_BUTTON)

    def open_report(self) -> "ReportPage":
        self.tap(self.NAV_REPORT)
        return ReportPage(self.driver)

    def is_open(self, timeout: float = 30) -> bool:
        return self.is_shown(self.USER_NAME, timeout)

    def user_name(self) -> str:
        return self.text_of(self.USER_NAME)

    def user_subtitle(self) -> str:
        return self.text_of(self.USER_SUBTITLE)

    def open_profile(self) -> "ProfilePage":
        self.tap(self.NAV_PROFILE)
        return ProfilePage(self.driver)

    def open_notifications(self) -> "NotificationsPage":
        self.tap("home_bell")
        return NotificationsPage(self.driver)

    def open_overtime(self) -> "OvertimePage":
        self.tap("home_overtime")
        return OvertimePage(self.driver)

    def open_approvals(self) -> "ApprovalsPage":
        self.tap("home_approvals")
        return ApprovalsPage(self.driver)

    def open_apply_leave(self) -> "LeaveApplyPage":
        self.tap(self.APPLY_LEAVE)
        return LeaveApplyPage(self.driver)


class ProfilePage(BasePage):
    NAME = "profile_name"
    DESIGNATION = "profile_designation"
    LOGOUT = "profile_logout"
    LOGOUT_CONFIRM = "logout_confirm"

    def name(self) -> str:
        return self.text_of(self.NAME)

    def designation(self) -> str:
        return self.text_of(self.DESIGNATION)

    def open_my_documents(self) -> "DocumentsPage":
        self.tap("profile_my_profile")
        self.tap("my_profile_documents")
        return DocumentsPage(self.driver)

    def open_edit_contact(self) -> "EditContactPage":
        self.tap("profile_edit")
        return EditContactPage(self.driver)

    def open_payslips(self) -> "PayslipsPage":
        self.tap("profile_payslips")
        return PayslipsPage(self.driver)

    def logout(self) -> LoginPage:
        self.tap(self.LOGOUT)
        self.tap(self.LOGOUT_CONFIRM)
        return LoginPage(self.driver)


class ReportPage(BasePage):
    MONTH_TITLE = "report_month_title"
    SUMMARY = "report_summary"
    ERROR = "report_error"

    def month_title(self) -> str:
        return self.text_of(self.MONTH_TITLE)

    def wait_loaded(self, timeout: float = 20) -> str:
        """'summary' when the month loaded, 'error' when the API refused."""
        def done(_):
            if self.driver.find_elements("id", self.SUMMARY):
                return "summary"
            if self.driver.find_elements("id", self.ERROR):
                return "error"
            return False
        return self.wait(timeout).until(done)

    def location_text(self, date: str, timeout: float = 10) -> str | None:
        """Clock-in/out method line of a day (APP-BE-06); None when not shown."""
        test_id = f"report_location_{date}"
        return self.text_of(test_id) if self.is_shown(test_id, timeout) else None

    # Corrections (APP-BE-02)
    REG_IN = "regularize_clock_in"
    REG_REASON = "regularize_reason"
    REG_SUBMIT = "regularize_submit"

    def regularize(self, date: str, clock_in: str, reason: str) -> None:
        self.tap(f"report_regularize_{date}")
        self.type(self.REG_IN, clock_in)
        self.type(self.REG_REASON, reason)
        self.tap(self.REG_SUBMIT)

    def has_pending_request(self, date: str, timeout: float = 20) -> bool:
        return self.is_shown(f"regularization_cancel_{date}", timeout)

    def cancel_request(self, date: str) -> None:
        self.tap(f"regularization_cancel_{date}")


class PayslipsPage(BasePage):
    EMPTY = "payslips_empty"
    NET_PAY = "payslip_net_pay"

    def first_item_or_empty(self, timeout: float = 20):
        """The first payslip element, or the string 'empty'."""
        def done(drv):
            items = drv.find_elements(
                "-android uiautomator", 'new UiSelector().resourceIdMatches("payslip_item_.*")')
            if items:
                return items[0]
            if drv.find_elements("id", self.EMPTY):
                return "empty"
            return False
        return self.wait(timeout).until(done)


class LeaveApplyPage(BasePage):
    TYPE = "leave_type"
    START = "leave_start"
    END = "leave_end"
    REASON = "leave_reason"
    SUBMIT = "leave_submit"
    ERROR = "leave_form_error"

    def fill(self, start: str, end: str, reason: str) -> None:
        self.el(self.TYPE)  # types loaded
        self.type(self.START, start)
        self.type(self.END, end)
        self.type(self.REASON, reason)

    ATTACH = "leave_attach"

    def submit(self) -> None:
        self.tap(self.SUBMIT)


class NotificationsPage(BasePage):
    TAB_NEWS = "tab_news"
    EMPTY = "notifications_empty"
    NEWS_CONTENT = "news_content"

    def feed_loaded(self, timeout: float = 20):
        """'empty' or the first feed item element."""
        def done(drv):
            items = drv.find_elements("-android uiautomator", 'new UiSelector().resourceIdMatches("feed_item_.*")')
            if items:
                return items[0]
            if drv.find_elements("id", self.EMPTY):
                return "empty"
            return False
        return self.wait(timeout).until(done)

    def open_news(self, announcement_id: str) -> str:
        self.tap(self.TAB_NEWS)
        self.tap(f"news_item_{announcement_id}")
        return self.all_text(self.NEWS_CONTENT)


class DocumentsPage(BasePage):
    EMPTY = "documents_empty"

    def letter_shown(self, letter_type: str) -> bool:
        return self.is_shown(f"letter_{letter_type}")

    def documents_loaded(self, timeout: float = 20):
        def done(drv):
            items = drv.find_elements("-android uiautomator", 'new UiSelector().resourceIdMatches("document_item_.*")')
            if items:
                return items
            if drv.find_elements("id", self.EMPTY):
                return "empty"
            return False
        return self.wait(timeout).until(done)


class EditContactPage(BasePage):
    SAVE = "contact_save"
    ERROR = "contact_error"

    def set(self, field: str, value: str) -> None:
        self.type(f"contact_{field}", value)

    def save(self) -> None:
        self.tap(self.SAVE)


class OvertimePage(BasePage):
    def register(self, work_date: str, hours: str, reason: str) -> None:
        self.tap("overtime_register")
        self.el("overtime_rate")
        self.type("overtime_date", work_date)
        self.type("overtime_hours", hours)
        self.type("overtime_reason", reason)
        self.tap("overtime_submit")


class ApprovalsPage(BasePage):
    def open_overtime_tab(self) -> None:
        self.tap("approvals_overtime_tab")

    def open_leave_tab(self) -> None:
        self.tap("approvals_leave_tab")

    def decide(self, request_id: str, approve: bool, comments: str = "") -> None:
        self.tap(("approve_" if approve else "reject_") + request_id)
        if comments:
            self.type("decision_comments", comments)
        self.tap("decision_confirm")


class AiChatPage(BasePage):
    INPUT = "ai_input"
    SEND = "ai_send"
    NOTE = "ai_privacy_note"
    CONSENT_ACCEPT = "ai_consent_accept"

    def ask(self, question: str) -> None:
        self.type(self.INPUT, question)
        self.tap(self.SEND)
        # Asked once per install before the first question leaves the device.
        if self.is_shown(self.CONSENT_ACCEPT, 3):
            self.tap(self.CONSENT_ACCEPT)

    def wait_reply(self, index: int, timeout: float = 180):
        """'answer' or 'error' for the assistant bubble at [index]."""
        def done(drv):
            if drv.find_elements("id", f"ai_error_{index}"):
                return "error"
            if drv.find_elements("id", f"ai_message_{index}") and not drv.find_elements(
                    "-android uiautomator", 'new UiSelector().descriptionContains("Answering")') and not drv.find_elements(
                    "-android uiautomator", 'new UiSelector().descriptionContains("Đang trả lời")'):
                return "answer"
            return False
        return self.wait(timeout).until(done)
