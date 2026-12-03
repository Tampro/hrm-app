"""Locators by `TestId` (Flutter `Semantics.identifier` → Android resource-id).

Ids live in lib/core/ui/test_ids.dart. No XPath, no sleep(): explicit waits only.
"""
from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

DEFAULT_TIMEOUT = 20


class BasePage:
    def __init__(self, driver):
        self.driver = driver

    def wait(self, timeout: float = DEFAULT_TIMEOUT) -> WebDriverWait:
        return WebDriverWait(self.driver, timeout)

    def el(self, test_id: str, timeout: float = DEFAULT_TIMEOUT):
        return self.wait(timeout).until(
            EC.presence_of_element_located((AppiumBy.ID, test_id))
        )

    def is_shown(self, test_id: str, timeout: float = DEFAULT_TIMEOUT) -> bool:
        try:
            self.el(test_id, timeout)
            return True
        except Exception:
            return False

    def tap(self, test_id: str) -> None:
        """Tap once the element has stopped moving: Home lays out in steps (holiday
        card, balances) and a tap computed mid-layout lands on the card below."""
        self.wait().until(EC.element_to_be_clickable((AppiumBy.ID, test_id)))
        self.wait().until(lambda _: self._stable(test_id)).click()

    def _stable(self, test_id: str):
        """The element when two reads 300 ms apart give the same rectangle, else False."""
        import time
        first = self.driver.find_element(AppiumBy.ID, test_id).rect
        time.sleep(0.3)
        element = self.driver.find_element(AppiumBy.ID, test_id)
        return element if element.rect == first else False

    def type(self, test_id: str, text: str) -> None:
        """Tap the field, then type into the EditText Flutter exposes inside it."""
        container = self.el(test_id)
        container.click()
        fields = container.find_elements(AppiumBy.CLASS_NAME, "android.widget.EditText")
        target = fields[0] if fields else container
        target.clear()
        target.send_keys(text)

    def text_of(self, test_id: str) -> str:
        """Flutter puts the label in `text` or `content-desc` depending on the widget."""
        element = self.el(test_id)
        value = element.text or element.get_attribute("content-desc") or ""
        if value:
            return value
        children = element.find_elements(AppiumBy.XPATH, ".//*")
        for child in children:
            value = child.text or child.get_attribute("content-desc") or ""
            if value:
                return value
        return ""

    def all_text(self, test_id: str) -> str:
        """Every text/content-desc under the element, joined (cards with several labels)."""
        element = self.el(test_id)
        parts = [self.text_of_now(element)]
        parts += [self.text_of_now(child) for child in element.find_elements(AppiumBy.XPATH, ".//*")]
        return " | ".join(p for p in parts if p)

    SNACKBAR = "snackbar_message"

    def snackbar_text(self, timeout: float = DEFAULT_TIMEOUT) -> str:
        """Text of the SnackBar `showError` shows (API errors, confirmations)."""
        return self.text_of_now(self.el(self.SNACKBAR, timeout))

    @staticmethod
    def text_of_now(element) -> str:
        return element.text or element.get_attribute("content-desc") or ""
