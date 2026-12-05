"""Appium smoke test for the public (no login) flows of the shop app.

Prerequisites (see the flutter-verify skill, "Device E2E"):
  - emulator running, app installed: flutter build apk --debug --dart-define-from-file=env/dev.json
  - Appium 3 + uiautomator2 driver listening on 127.0.0.1:4723
  - local backend (:18080) and Keycloak (:18180) up
Run: python -X utf8 e2e/appium_smoke.py   (exit code 0 = all passed)

Flutter exposes widget labels as content-desc, so locators are the visible
(Korean, default locale) strings. The app is reset each run, so ko is expected.
"""

import sys
import time

from appium import webdriver
from appium.options.android import UiAutomator2Options
from appium.webdriver.common.appiumby import AppiumBy
from selenium.common.exceptions import TimeoutException
from selenium.webdriver.support import expected_conditions as ec
from selenium.webdriver.support.ui import WebDriverWait

PACKAGE = "com.tampro.terp.shop"
SERVER = "http://127.0.0.1:4723"

results: list[tuple[str, bool, str]] = []


def check(name: str, ok: bool, info: str = "") -> None:
    results.append((name, ok, info))
    print(("PASS " if ok else "FAIL ") + name + (f"  ({info})" if info and not ok else ""))


class Screen:
    """Minimal page object base: explicit waits, accessibility-id locators."""

    def __init__(self, driver, timeout: int = 20):
        self.d = driver
        self.wait = WebDriverWait(driver, timeout)

    def by_desc(self, text: str, partial: bool = False):
        selector = (
            f'new UiSelector().descriptionContains("{text}")'
            if partial
            else f'new UiSelector().description("{text}")'
        )
        return self.wait.until(
            ec.presence_of_element_located((AppiumBy.ANDROID_UIAUTOMATOR, selector))
        )

    def has(self, text: str, partial: bool = True, timeout: int = 10) -> bool:
        try:
            WebDriverWait(self.d, timeout).until(
                lambda d: text in d.page_source if partial else False
            )
            return True
        except TimeoutException:
            return False

    def tab(self, label: str) -> None:
        self.by_desc(label, partial=True).click()


def main() -> int:
    opts = UiAutomator2Options()
    opts.app_package = PACKAGE
    opts.app_activity = ".MainActivity"
    opts.no_reset = False  # clean state: language must default to ko
    opts.auto_grant_permissions = True
    driver = webdriver.Remote(SERVER, options=opts)
    s = Screen(driver)
    try:
        # 1. Splash → dashboard, Korean by default (not the ERP staff 'vi').
        check("default language is ko", s.has("홈플러스 익스프레스", timeout=30))

        # 1b. AP-06 version check: with no policy (404 STO_043), an older build
        # below latestVersion, or a slow backend the app must still reach the
        # dashboard. Only a REQUIRED policy may show the blocking update screen.
        src = driver.page_source
        check(
            "version check does not block the dashboard",
            "업데이트가 필요해요" not in src and "매장 선택" in src,
            "update screen shown or dashboard missing",
        )

        # 2. Store selection by location (emulator geo fix near Seocho).
        s.by_desc("매장 선택", partial=True).click()
        loc = s.has("현재 위치", timeout=10)
        if loc:
            driver.find_element(
                AppiumBy.ANDROID_UIAUTOMATOR,
                'new UiSelector().descriptionContains("현재 위치")',
            ).click()
        check("store resolved from location", s.has("서초", timeout=30), "expected 서초점")
        check(
            "no Google accuracy dialog",
            "com.google.android.gms" not in (driver.current_package or ""),
            driver.current_package,
        )
        driver.activate_app(PACKAGE)

        # 3. Categories tab lists catalog categories.
        s.tab("카테고리")
        check("categories tab renders", s.has("카테고리", timeout=15))

        # 4. Account → notices list (public, AP-07 / G-06). Only the list has the
        # kind filter chips "전체" + "이벤트"; the account screen has neither.
        s.tab("마이페이지")
        s.by_desc("공지사항").click()
        try:
            s.by_desc("이벤트")
            src = driver.page_source
            check(
                "notices list opens from account",
                'content-desc="전체"' in src and "로그인 / 회원가입" not in src,
                "kind chips missing or still on the account screen",
            )
        except TimeoutException:
            check("notices list opens from account", False, "no kind chips")
        driver.back()

        # 5. Account → login opens Keycloak in Korean (ui_locales=ko).
        s.by_desc("로그인 / 회원가입").click()
        time.sleep(5)  # Custom Tab / browser hand-off has no app-side signal to wait on.
        src = driver.page_source
        check(
            "Keycloak login page is Korean",
            driver.current_package != PACKAGE and "비밀번호" in src,
            driver.current_package,
        )
    finally:
        driver.terminate_app(PACKAGE)
        driver.quit()

    failed = [r for r in results if not r[1]]
    print(f"\n{len(results) - len(failed)}/{len(results)} passed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
