/**
 * Temporary-password hand-off (AUTH_004 → initial-password screen). Memory only: never stored, cleared as soon as it is
 * used or the user leaves the screen. Same approach as the web (lib/auth/pending-login).
 */
let pending: { username: string; password: string } | null = null;

export const pendingLogin = {
  set(username: string, password: string) {
    pending = { username, password };
  },
  get: () => pending,
  clear() {
    pending = null;
  },
};
