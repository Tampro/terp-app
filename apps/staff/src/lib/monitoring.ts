import * as Sentry from '@sentry/react-native';
import type { ComponentType } from 'react';

import { scrubBreadcrumb, scrubEvent } from './scrub';

/**
 * Crash / error reporting (plan P-05, NFR-OBS-01). Off unless EXPO_PUBLIC_SENTRY_DSN is set (a DSN is public by design:
 * it only allows sending events). Off in development unless EXPO_PUBLIC_SENTRY_IN_DEV=1.
 * TODO(assumption): source-map upload (config plugin `@sentry/react-native/expo` + SENTRY_AUTH_TOKEN on EAS) waits for the
 * Sentry org / project; without it stack traces of release builds stay minified.
 */
const dsn = process.env.EXPO_PUBLIC_SENTRY_DSN;
export const monitoringEnabled = !!dsn && (!__DEV__ || process.env.EXPO_PUBLIC_SENTRY_IN_DEV === '1');

if (monitoringEnabled) {
  Sentry.init({
    dsn,
    environment: process.env.EXPO_PUBLIC_APP_ENV ?? (__DEV__ ? 'development' : 'production'),
    sendDefaultPii: false,
    attachScreenshot: false,
    attachViewHierarchy: false,
    tracesSampleRate: 0,
    beforeSend: (event) => scrubEvent(event),
    beforeBreadcrumb: (crumb) => scrubBreadcrumb(crumb),
  });
}

/** Wraps the root component when monitoring is on (error boundary + touch breadcrumbs); otherwise returns it unchanged. */
type Root = ComponentType<Record<string, unknown>>;
export function withMonitoring(Root: Root): Root {
  return monitoringEnabled ? Sentry.wrap(Root) : Root;
}

/** Report an unexpected error (not a backend business error: those are shown to the user, not reported). */
export function reportError(e: unknown) {
  if (monitoringEnabled) Sentry.captureException(e);
}
