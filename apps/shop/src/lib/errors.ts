// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { ApiError } from '@terp/core';
import type { TranslationKey } from '@terp/i18n';

type T = (key: TranslationKey, params?: Record<string, string | number>) => string;

/**
 * Text for an error shown to the user.
 * - A backend error (it has a `code`) keeps the backend's own message: it is already in the user's language.
 * - No connection (status 0) → the offline text.
 * - 5xx without a backend code (the gateway's own error page: service down / restarting) → "service unavailable",
 *   never "HTTP 500".
 */
export function errorText(e: unknown, t: T): string {
  if (e instanceof ApiError) {
    if (e.status === 0) return t('state.offline');
    const backendCode = e.code && e.code !== 'UNKNOWN';
    if (!backendCode && e.status >= 500) return t('state.serverError');
    if (e.message && !/^HTTP \d{3}$/.test(e.message)) return e.message;
    return e.status >= 500 ? t('state.serverError') : t('state.unknownError');
  }
  return t('state.unknownError');
}
