import { act, render, screen } from '@testing-library/react-native';
import { Text } from 'react-native';

import { languageStore, pickLanguage, translate, useT } from './i18n';
import en from './locales/en';
import ko from './locales/ko';
import vi from './locales/vi';
import { WEB_TEXTS } from './web.generated';

afterEach(() => languageStore.reset('vi'));

describe('translate', () => {
  it('uses mobile texts and the texts synced from the web', () => {
    expect(translate('vi', 'home.scan')).toBe('Quét QR (camera)');
    expect(translate('ko', 'login.title')).toBe(WEB_TEXTS.ko['login.title']);
    expect(translate('en', 'menu.logout')).toBe(WEB_TEXTS.en['menu.logout']);
  });

  it('replaces every {param}', () => {
    expect(translate('en', 'home.permissions', { n: 3 })).toBe('Permissions: 3');
    expect(translate('en', 'common.minLength', { n: 10 })).toBe('At least 10 characters');
  });

  it('falls back to the key for an unknown key', () => {
    expect(translate('vi', 'nope.key' as never)).toBe('nope.key');
  });
});

describe('locales', () => {
  it('vi and ko have every mobile key and no empty text (typecheck also enforces the key set)', () => {
    for (const dict of [vi, ko]) {
      expect(Object.keys(dict).sort()).toEqual(Object.keys(en).sort());
      expect(Object.values(dict).every((v) => v.trim().length > 0)).toBe(true);
    }
  });

  it('the synced web texts cover the same keys in all three languages', () => {
    const keys = Object.keys(WEB_TEXTS.en).sort();
    expect(Object.keys(WEB_TEXTS.vi).sort()).toEqual(keys);
    expect(Object.keys(WEB_TEXTS.ko).sort()).toEqual(keys);
  });

  it('mobile keys do not shadow a synced web key', () => {
    const web = new Set(Object.keys(WEB_TEXTS.en));
    expect(Object.keys(en).filter((k) => web.has(k))).toEqual([]);
  });
});

describe('pickLanguage', () => {
  it('maps the device locale to vi / en / ko, otherwise vi', () => {
    expect(pickLanguage('ko-KR')).toBe('ko');
    expect(pickLanguage('en_US')).toBe('en');
    expect(pickLanguage('vi')).toBe('vi');
    expect(pickLanguage('fr-FR')).toBe('vi');
    expect(pickLanguage(undefined)).toBe('vi');
  });
});

describe('languageStore + useT', () => {
  function Label() {
    const t = useT();
    return <Text testID="label">{t('scan.allow')}</Text>;
  }

  it('re-renders on change and saves the pick', async () => {
    const saved: string[] = [];
    await languageStore.init({ get: async () => null, set: async (v) => void saved.push(v) });
    await render(<Label />);
    expect(screen.getByTestId('label')).toHaveTextContent('Cho phép camera');
    await act(() => languageStore.set('ko'));
    expect(screen.getByTestId('label')).toHaveTextContent('카메라 허용');
    expect(saved).toEqual(['ko']);
  });

  it('init restores a saved language and ignores an unknown value', async () => {
    await languageStore.init({ get: async () => 'en', set: async () => {} });
    expect(languageStore.get()).toBe('en');
    languageStore.reset('vi');
    await languageStore.init({ get: async () => 'fr', set: async () => {} });
    expect(languageStore.get()).toBe('vi');
  });
});
