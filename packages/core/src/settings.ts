import type { ApiClient } from './api';

/** GET /v1/settings/public (no auth): only the blocks the apps read. Every field optional. */
export interface PublicSettings {
  system?: {
    defaultLanguage?: string;
    dateFormat?: string;
    timeFormat?: string;
    defaultTimezone?: string;
  };
  brand?: {
    titleText?: string | null;
    themeColor?: string | null;
    themeMode?: 'LIGHT' | 'DARK' | 'SYSTEM' | null;
    logoLightUrl?: string | null;
    logoDarkUrl?: string | null;
  };
  currency?: {
    defaultCurrencyCode?: string;
    defaultCurrencySymbol?: string;
  };
}

export function createSettingsService(api: ApiClient) {
  return {
    public: () => api.request<PublicSettings>('/v1/settings/public', { auth: false }),
  };
}
