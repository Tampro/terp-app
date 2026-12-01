// Language switch on the device + Accept-Language: the backend's own message follows the chosen language.
// Same prerequisites as login.e2e.test.js (emulator, Appium on 4723, Metro for apps/staff, real gateway).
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
  await page.ensureLoggedOut(120000);
});

after(async () => {
  try {
    await page?.language('vi'); // leave the app in Vietnamese for the other specs
  } finally {
    await driver?.deleteSession();
  }
});

test('labels and the backend error message follow the chosen language (ko, then vi)', async (t) => {
  try {
    await page.language('ko');
    // a Pressable has no text of its own (it is in a child Text): look for the translated field label
    await driver.$('android=new UiSelector().text("아이디")').waitForDisplayed({ timeout: 10000 });

    await page.login('zz_e2e_nobody', 'wrong-password-1');
    await page.error.waitForDisplayed({ timeout: 20000 });
    const ko = await page.error.getText();
    assert.match(ko, /^AUTH_001: /);
    assert.match(ko, /[가-힣]/, `expected a Korean message, got: ${ko}`);

    await page.language('vi');
    await page.login('zz_e2e_nobody', 'wrong-password-1');
    await driver.waitUntil(async () => /[ăâđêôơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]/i.test(await page.error.getText()), {
      timeout: 20000,
      timeoutMsg: 'message did not switch to Vietnamese',
    });
  } catch (e) {
    await snap(driver, t.name);
    throw e;
  }
});
