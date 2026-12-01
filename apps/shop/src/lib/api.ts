import { createApiClient, memoryTokenStorage, type TokenStorage, type Tokens } from '@terp/core';
import { languageStore, type LanguageStorage } from '@terp/i18n';
import * as SecureStore from 'expo-secure-store';
import { Platform } from 'react-native';

import { API_URL, CLIENT_ID, REALM_BASE } from './config';

const KEY = 'erp.shop.tokens';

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

/** Keycloak token answer (snake_case) → the app's token pair. */
export function fromKeycloak(body: { access_token?: string; refresh_token?: string; expires_in?: number; refresh_expires_in?: number }): Tokens {
  return {
    accessToken: body.access_token,
    refreshToken: body.refresh_token,
    expiresIn: body.expires_in,
    refreshExpiresIn: body.refresh_expires_in,
  };
}

/** Refresh against the customer realm (rotating refresh tokens, reuse 0): the core client calls this once for all 401s. */
export async function keycloakRefresh(refreshToken: string): Promise<Tokens> {
  const res = await fetch(`${REALM_BASE}/token`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded', Accept: 'application/json' },
    body: new URLSearchParams({ grant_type: 'refresh_token', refresh_token: refreshToken, client_id: CLIENT_ID }).toString(),
  });
  if (!res.ok) throw new Error(`refresh ${res.status}`);
  return fromKeycloak(await res.json());
}

let onSessionExpired: (() => void) | undefined;
export function setSessionExpiredHandler(fn: () => void) {
  onSessionExpired = fn;
}

export const api = createApiClient({
  baseUrl: API_URL,
  storage: secureStorage,
  language: () => languageStore.get(),
  timezone: () => Intl.DateTimeFormat().resolvedOptions().timeZone,
  refresh: keycloakRefresh,
  onSessionExpired: () => onSessionExpired?.(),
});

const LANG_KEY = 'erp.shop.language';
let webLanguage: string | null = null;
export const languageStorage: LanguageStorage =
  Platform.OS === 'web'
    ? { get: async () => webLanguage, set: async (v) => void (webLanguage = v) }
    : { get: () => SecureStore.getItemAsync(LANG_KEY), set: (v) => SecureStore.setItemAsync(LANG_KEY, v) };

export { ApiError } from '@terp/core';
