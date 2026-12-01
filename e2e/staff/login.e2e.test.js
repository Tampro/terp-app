// Staff login against the REAL gateway (emulator → host = 10.0.2.2). Needs: emulator, Appium on 4723,
// Metro for apps/staff with EXPO_PUBLIC_API_URL=http://10.0.2.2:18080/api, Expo Go installed.
// A successful login needs E2E_STAFF_USERNAME / E2E_STAFF_PASSWORD (skipped otherwise).
import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';

import { LoginPage } from '../pages/login.page.js';
import { openExpoUrl, snap, startSession } from '../support/driver.js';

let driver;
let page;

before(async () => {
  driver = await startSession();
  await openExpoUrl(driver);
  page = new LoginPage(driver);
  await page.ensureLoggedOut(120000); // first bundle load in Expo Go can be slow
});

after(async () => {
  await driver?.deleteSession();
});

test('wrong password shows the backend message (AUTH_001)', async (t) => {
  try {
    await page.login('zz_e2e_nobody', 'wrong-password-1');
    await page.error.waitForDisplayed({ timeout: 20000 });
    assert.match(await page.error.getText(), /^AUTH_001: /);
  } catch (e) {
    await snap(driver, t.name);
    throw e;
  }
});

test('valid account logs in, survives an app restart, then logs out', async (t) => {
  const user = process.env.E2E_STAFF_USERNAME;
  const pass = process.env.E2E_STAFF_PASSWORD;
  if (!user || !pass) return t.skip('E2E_STAFF_USERNAME / _PASSWORD not set');
  try {
    await page.login(user, pass);
    await page.homeName.waitForDisplayed({ timeout: 20000 });
    // restart: tokens must come back from SecureStore
    await driver.execute('mobile: terminateApp', { appId: 'host.exp.exponent' });
    await openExpoUrl(driver);
    await page.homeName.waitForDisplayed({ timeout: 60000 });
    await page.logout.click();
    await page.submit.waitForDisplayed({ timeout: 15000 });
  } catch (e) {
    await snap(driver, t.name);
    throw e;
  }
});
