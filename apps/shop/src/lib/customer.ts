import * as AuthSession from 'expo-auth-session';
import { useSyncExternalStore } from 'react';

import { MemberApi, type Member } from '@/services/shop.service';

import { api, setSessionExpiredHandler } from './api';
import { CLIENT_ID, REALM_BASE, REDIRECT_URI } from './config';

/**
 * Customer session. Browsing is public (guest); login = Keycloak PKCE (customer realm), then membership of this shop:
 * GET /me → 404 MEM_004 means "logged in, not a member yet" → join screen (terms + privacy required, marketing optional).
 */
export type CustomerState =
  | { status: 'restoring'; member: null }
  | { status: 'guest'; member: null; notice?: 'expired' }
  | { status: 'needsJoin'; member: null }
  | { status: 'member'; member: Member };

let state: CustomerState = { status: 'restoring', member: null };
const listeners = new Set<() => void>();
const cleanups = new Set<() => void>();
const set = (s: CustomerState) => {
  state = s;
  listeners.forEach((fn) => fn());
};

const discovery = {
  authorizationEndpoint: `${REALM_BASE}/auth`,
  tokenEndpoint: `${REALM_BASE}/token`,
  endSessionEndpoint: `${REALM_BASE}/logout`,
};

async function loadMembership() {
  try {
    set({ status: 'member', member: await MemberApi.get() });
  } catch (e) {
    if ((e as { code?: string })?.code === 'MEM_004') set({ status: 'needsJoin', member: null });
    else throw e;
  }
}

export const customer = {
  get: () => state,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  onSignOut(fn: () => void) {
    cleanups.add(fn);
    return () => cleanups.delete(fn);
  },

  async restore() {
    const t = await api.storage.get().catch(() => null);
    if (!t?.accessToken) return set({ status: 'guest', member: null });
    try {
      await loadMembership();
    } catch {
      await api.storage.set(null).catch(() => {});
      set({ status: 'guest', member: null });
    }
  },

  /**
   * Opens the realm login page (browser), PKCE S256. Returns false when the user cancels. The registered redirect is
   * homeplus-express://callback only: in Expo Go (exp:// URLs) Keycloak refuses it, so login needs a development build.
   */
  async login(): Promise<boolean> {
    const request = new AuthSession.AuthRequest({
      clientId: CLIENT_ID,
      redirectUri: REDIRECT_URI,
      scopes: ['openid'],
      usePKCE: true,
      codeChallengeMethod: AuthSession.CodeChallengeMethod.S256,
    });
    const result = await request.promptAsync(discovery);
    if (result.type !== 'success' || !result.params.code) return false;
    const token = await AuthSession.exchangeCodeAsync(
      {
        clientId: CLIENT_ID,
        code: result.params.code,
        redirectUri: REDIRECT_URI,
        extraParams: request.codeVerifier ? { code_verifier: request.codeVerifier } : undefined,
      },
      discovery,
    );
    await api.storage.set({ accessToken: token.accessToken, refreshToken: token.refreshToken, expiresIn: token.expiresIn });
    await loadMembership();
    return true;
  },

  async join(marketingAgreed: boolean) {
    set({ status: 'member', member: await MemberApi.join(marketingAgreed) });
  },

  /** Best-effort realm logout (refresh token revoked), then local clean-up. */
  async logout() {
    const t = await api.storage.get().catch(() => null);
    if (t?.refreshToken)
      await fetch(discovery.endSessionEndpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ client_id: CLIENT_ID, refresh_token: t.refreshToken }).toString(),
      }).catch(() => {});
    await api.storage.set(null).catch(() => {});
    cleanups.forEach((fn) => fn());
    set({ status: 'guest', member: null });
  },

  expired() {
    if (state.status === 'guest' || state.status === 'restoring') return;
    cleanups.forEach((fn) => fn());
    set({ status: 'guest', member: null, notice: 'expired' });
  },

  /** Tests only. */
  reset(s: CustomerState = { status: 'restoring', member: null }) {
    cleanups.clear();
    set(s);
  },
};

setSessionExpiredHandler(() => customer.expired());

export function useCustomer() {
  return useSyncExternalStore(customer.subscribe, customer.get, customer.get);
}
