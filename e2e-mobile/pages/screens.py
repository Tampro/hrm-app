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
