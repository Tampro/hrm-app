"""Page objects of the HRM app. One class per screen; ids from test_ids.dart."""
from .base import BasePage


class OnboardingPage(BasePage):
    SIGN_IN = "onboarding_sign_in"

    def is_open(self) -> bool:
        return self.is_shown(self.SIGN_IN)

    def go_to_login(self) -> "LoginPage":
        self.tap(self.SIGN_IN)
        return LoginPage(self.driver)


class LoginPage(BasePage):
    USERNAME = "login_username"
    PASSWORD = "login_password"
    SUBMIT = "login_submit"
    FORGOT = "login_forgot"

    def is_open(self, timeout: float = 20) -> bool:
        return self.is_shown(self.SUBMIT, timeout)

    def login(self, username: str, password: str) -> None:
        self.type(self.USERNAME, username)
        self.type(self.PASSWORD, password)
        # hide_keyboard() fails on Flutter text fields ("cannot be hidden");
        # the button stays reachable inside the scroll view, so just tap it.
        self.tap(self.SUBMIT)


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


class ProfilePage(BasePage):
    NAME = "profile_name"
    DESIGNATION = "profile_designation"
    LOGOUT = "profile_logout"
    LOGOUT_CONFIRM = "logout_confirm"

    def name(self) -> str:
        return self.text_of(self.NAME)

    def designation(self) -> str:
        return self.text_of(self.DESIGNATION)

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
