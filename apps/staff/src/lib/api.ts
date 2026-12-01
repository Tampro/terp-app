import { createApiClient, createAuthService, createSettingsService, memoryTokenStorage, type TokenStorage, type Tokens } from '@terp/core';
import { languageStore, type LanguageStorage } from '@terp/i18n';
import * as SecureStore from 'expo-secure-store';
import { Platform } from 'react-native';

// Gateway base incl. /api (paths start at /v1). On a phone use the PC's LAN IP,
// e.g. EXPO_PUBLIC_API_URL=http://192.168.1.10:18080/api. EXPO_PUBLIC_* values are public: no secrets here.
export const API_URL = process.env.EXPO_PUBLIC_API_URL ?? 'http://localhost:18080/api';

const KEY = 'erp.staff.tokens';

/** SecureStore (Keychain / Keystore). It has no web support, so web keeps the tokens in memory only. */
const secureStorage: TokenStorage =
  Platform.OS === 'web'
    ? memoryTokenStorage()
    : {
        async get() {
          const raw = await SecureStore.getItemAsync(KEY);
          return raw ? (JSON.parse(raw) as Tokens) : null;
        },
        async set(t) {
          if (t) await SecureStore.setItemAsync(KEY, JSON.stringify(t));
          else await SecureStore.deleteItemAsync(KEY);
        },
      };

/** Set by lib/session.ts (it imports this file, so the link is made at run time, not by import). */
let onSessionExpired: (() => void) | undefined;
export function setSessionExpiredHandler(fn: () => void) {
  onSessionExpired = fn;
}

export const api = createApiClient({
  baseUrl: API_URL,
  storage: secureStorage,
  // the backend localizes `message` by Accept-Language: follow the language picked in the app
  language: () => languageStore.get(),
  timezone: () => Intl.DateTimeFormat().resolvedOptions().timeZone,
  onSessionExpired: () => onSessionExpired?.(),
});

export const AuthApi = createAuthService(api);
export const SettingsApi = createSettingsService(api);
export { ApiError, type Me } from '@terp/core';

/** The chosen language is kept next to the tokens (SecureStore; memory on web). */
const LANG_KEY = 'erp.staff.language';
let webLanguage: string | null = null;
export const languageStorage: LanguageStorage =
  Platform.OS === 'web'
    ? { get: async () => webLanguage, set: async (v) => void (webLanguage = v) }
    : { get: () => SecureStore.getItemAsync(LANG_KEY), set: (v) => SecureStore.setItemAsync(LANG_KEY, v) };
