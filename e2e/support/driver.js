import { mkdirSync } from 'node:fs';
import { remote } from 'webdriverio';

/**
 * Android session through Appium 2+/3 (UiAutomator2). App = Expo Go (dev phase) opened on the Metro URL;
 * later a dev build: set E2E_APP (apk path) instead. W3C vendor keys go under `appium:`.
 */
export async function startSession() {
  const app = process.env.E2E_APP;
  return remote({
    hostname: process.env.APPIUM_HOST ?? '127.0.0.1',
    port: Number(process.env.APPIUM_PORT ?? 4723),
    path: '/',
    logLevel: 'warn',
    capabilities: {
      platformName: 'Android',
      'appium:automationName': 'UiAutomator2',
      'appium:udid': process.env.E2E_UDID ?? 'emulator-5554',
      ...(app
        ? { 'appium:app': app }
        : { 'appium:appPackage': 'host.exp.exponent', 'appium:appActivity': '.experience.HomeActivity' }),
      'appium:noReset': true,
      'appium:newCommandTimeout': 240,
    },
  });
}

/** Opens the Metro bundle in Expo Go (dev phase only). */
export async function openExpoUrl(driver) {
  const url = process.env.E2E_EXPO_URL ?? 'exp://10.0.2.2:8081';
  await driver.execute('mobile: deepLink', { url, package: 'host.exp.exponent' });
}

/** Screenshot on failure: evidence for the report (course §6). */
export async function snap(driver, name) {
  mkdirSync('e2e-results', { recursive: true });
  await driver.saveScreenshot(`e2e-results/${name.replace(/[^\w-]+/g, '_')}.png`);
}
