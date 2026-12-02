# e2e-mobile — Appium tests of the HRM app

Python + pytest + Appium 3 (UiAutomator2), Page Object Model. Android only (iOS needs macOS).

```
conftest.py        driver fixture, autofill off, screenshots + page source on failure
pages/base.py      waits and actions by TestId (resource-id)
pages/screens.py   one class per screen
tests/test_auth.py login error, login → Home/Profile → logout, session restore
artifacts/         written on failure (git-ignored)
```

Run: emulator up, `appium` on :4723, ERP gateway on :18080, then

```bash
pip install -r requirements.txt
APP_TEST_USER=... APP_TEST_PASSWORD=... python -m pytest
```

Environment variables: `APP_TEST_USER`, `APP_TEST_PASSWORD` (or in `../.env`), `APP_APK` (default: debug APK of the repo), `APP_INSTALL=0` (skip reinstall), `ANDROID_UDID`, `APPIUM_URL`, `APP_TEST_NAME`, `APP_TEST_DESIGNATION`.

Locator ids are defined in `lib/core/ui/test_ids.dart`; keep both sides in sync. Details and pitfalls: `.claude/skills/mobile-test/SKILL.md`.
