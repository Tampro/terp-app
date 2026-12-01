import type { ApiClient, Tokens } from './api';

/** GET /v1/me: every field optional, consumers stay null-safe. */
export interface Me {
  id?: string;
  username?: string;
  fullName?: string;
  email?: string;
  companyId?: string;
  companyName?: string;
  superAdmin?: boolean;
  roles?: string[];
  permissions?: string[];
}

export function createAuthService(api: ApiClient) {
  return {
    /** POST /v1/auth/login. AUTH_004 = temporary password, AUTH_016 = email not verified. */
    async login(username: string, password: string) {
      const tokens = await api.request<Tokens>('/v1/auth/login', {
        method: 'POST',
        body: { username, password },
        auth: false,
      });
      await api.storage.set(tokens);
      return tokens;
    },
    me: () => api.request<Me>('/v1/me'),
    /** Always clears local tokens, even when the backend call fails (logout always answers 200). */
    async logout() {
      const t = await api.storage.get();
      try {
        if (t?.refreshToken)
          await api.request('/v1/auth/logout', { method: 'POST', body: { refreshToken: t.refreshToken }, auth: false });
      } catch {
        // ignore: the local session ends anyway
      } finally {
        await api.storage.set(null);
      }
    },
  };
}

export const hasPermission = (me: Me | null | undefined, ...codes: string[]) =>
  !!me && (me.superAdmin === true || codes.some((c) => me.permissions?.includes(c)));
