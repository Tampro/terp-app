/** Login / home screen (apps/staff src/app/index.tsx). Locators = testID → accessibility id `~id`. */
export class LoginPage {
  constructor(driver) {
    this.driver = driver;
  }

  el(id) {
    // Expo / RN on Android exposes testID as resource-id; accessibility id needs accessibilityLabel.
    return this.driver.$(`android=new UiSelector().resourceId("${id}")`);
  }

  get username() {
    return this.el('login-username');
  }
  get password() {
    return this.el('login-password');
  }
  get submit() {
    return this.el('login-submit');
  }
  get error() {
    return this.el('login-error');
  }
  get homeName() {
    return this.el('home-name');
  }
  /** Logout lives on the Me tab since M1. */
  async logout() {
    await this.el('tab-me').click();
    const btn = this.el('me-logout');
    await btn.waitForDisplayed({ timeout: 15000 });
    await btn.click();
  }

  /** Waits for either the form or the logged-in home, and logs out if needed (clean start). */
  async ensureLoggedOut(timeout = 60000) {
    await this.driver.waitUntil(async () => (await this.submit.isExisting()) || (await this.homeName.isExisting()), {
      timeout,
      timeoutMsg: 'login screen did not appear',
    });
    if (await this.homeName.isExisting()) {
      await this.logout();
      await this.submit.waitForDisplayed({ timeout: 15000 });
    }
  }

  /** Language buttons (components/language-switch.tsx): lang-vi / lang-en / lang-ko. */
  async language(code) {
    const btn = this.el(`lang-${code}`);
    await btn.waitForDisplayed({ timeout: 10000 });
    await btn.click();
  }

  async login(user, pass) {
    await this.username.clearValue();
    await this.password.clearValue();
    await this.username.setValue(user);
    await this.password.setValue(pass);
    if (await this.driver.isKeyboardShown()) await this.driver.hideKeyboard();
    await this.submit.click();
  }
}
