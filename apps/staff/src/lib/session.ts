import { useSyncExternalStore } from 'react';

import { api, AuthApi, setSessionExpiredHandler, type Me } from './api';

/**
 * Who is signed in. One store for the whole app (no extra library: useSyncExternalStore, like the language store).
 * - restoring: start-up, reading the saved tokens and GET /v1/me
 * - signedOut: show the (auth) screens
 * - signedIn: show the (tabs) screens; `me` holds roles + permissions (UI hints only, the backend re-checks)
 */
export type SessionState =
  | { status: 'restoring'; me: null; notice?: undefined }
  | { status: 'signedOut'; me: null; notice?: 'expired' }
  | { status: 'signedIn'; me: Me; notice?: undefined };

let state: SessionState = { status: 'restoring', me: null };
const listeners = new Set<() => void>();
/** Hooks run on sign-out (clear caches, unregister push…): rule #2, nothing of the previous user stays. */
const cleanups = new Set<() => void>();

function set(next: SessionState) {
  state = next;
  listeners.forEach((fn) => fn());
}

export const session = {
  get: () => state,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  onSignOut(fn: () => void) {
    cleanups.add(fn);
    return () => cleanups.delete(fn);
  },

  /** Start-up: saved tokens → /v1/me; any failure = signed out (an expired refresh token is not an error to show). */
  async restore() {
    const tokens = await api.storage.get().catch(() => null);
    if (!tokens?.accessToken) return set({ status: 'signedOut', me: null });
    try {
      set({ status: 'signedIn', me: await AuthApi.me() });
    } catch {
      await api.storage.set(null).catch(() => {});
      set({ status: 'signedOut', me: null });
    }
  },

  /** After login / initial password: tokens are already stored by the auth service. */
  async signedIn() {
    set({ status: 'signedIn', me: await AuthApi.me() });
  },

  /** Re-reads /v1/me (after a profile change). */
  async refreshMe() {
    if (state.status === 'signedIn') set({ status: 'signedIn', me: await AuthApi.me() });
  },

  async signOut() {
    await AuthApi.logout();
    cleanups.forEach((fn) => fn());
    set({ status: 'signedOut', me: null });
  },

  /** The API client gave up refreshing: tokens are already cleared; tell the user once on the login screen. */
  expired() {
    if (state.status !== 'signedIn') return;
    cleanups.forEach((fn) => fn());
    set({ status: 'signedOut', me: null, notice: 'expired' });
  },

  /** Tests only. */
  reset(next: SessionState = { status: 'restoring', me: null }) {
    cleanups.clear();
    set(next);
  },
};

setSessionExpiredHandler(() => session.expired());

export function useSession(): SessionState {
  return useSyncExternalStore(session.subscribe, session.get, session.get);
}

/** UI hint only: hide what the user cannot use; the backend still checks every call. */
export function useCan(...codes: string[]) {
  const s = useSession();
  return s.status === 'signedIn' && (s.me.superAdmin === true || codes.some((c) => s.me.permissions?.includes(c)));
}
