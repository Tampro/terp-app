/**
 * Telemetry scrubbing (plan rule #9 / NFR-OBS-01): nothing that identifies a person or a session leaves the device.
 * Pure functions on plain objects so they are unit-tested without the Sentry SDK.
 */

const SENSITIVE_KEY = /pass(word)?|token|secret|authorization|cookie|otp|pin|refresh|session/i;
const EMAIL = /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi;
const JWT = /\beyJ[\w-]+\.[\w-]+\.[\w-]+\b/g;
const BEARER = /Bearer\s+[\w.~+/-]+=*/gi;

/** Masks e-mails, JWTs and bearer tokens inside free text (error messages, breadcrumb messages). */
export function scrubText(s: string): string {
  return s.replace(BEARER, 'Bearer [redacted]').replace(JWT, '[jwt]').replace(EMAIL, '[email]');
}

/** Drops the query string and fragment: they can carry tokens (reset-password links) or personal filters. */
export function scrubUrl(url: string): string {
  const cut = url.search(/[?#]/);
  return cut === -1 ? url : url.slice(0, cut);
}

/** Deep copy with sensitive keys redacted and strings scrubbed (depth-limited). */
export function scrubValue<T>(v: T, depth = 0): T {
  if (depth > 6 || v === null || v === undefined) return v;
  if (typeof v === 'string') return scrubText(v) as T;
  if (Array.isArray(v)) return v.map((x) => scrubValue(x, depth + 1)) as T;
  if (typeof v === 'object') {
    const out: Record<string, unknown> = {};
    for (const [k, val] of Object.entries(v as Record<string, unknown>))
      out[k] = SENSITIVE_KEY.test(k) ? '[redacted]' : scrubValue(val, depth + 1);
    return out as T;
  }
  return v;
}

interface EventLike {
  user?: unknown;
  request?: { url?: string; headers?: unknown; cookies?: unknown; data?: unknown; query_string?: unknown };
  message?: string;
  exception?: { values?: { value?: string }[] };
  extra?: Record<string, unknown>;
  contexts?: Record<string, unknown>;
  breadcrumbs?: BreadcrumbLike[];
}

interface BreadcrumbLike {
  category?: string;
  message?: string;
  data?: Record<string, unknown>;
}

/** beforeSend: no user, no request headers / body / cookies, URLs without query, texts scrubbed. */
export function scrubEvent<E extends EventLike>(event: E): E {
  const e: E = { ...event };
  delete e.user;
  if (e.request) e.request = { url: e.request.url ? scrubUrl(e.request.url) : undefined };
  if (e.message) e.message = scrubText(e.message);
  if (e.exception?.values)
    e.exception = { ...e.exception, values: e.exception.values.map((x) => ({ ...x, value: x.value && scrubText(x.value) })) };
  if (e.extra) e.extra = scrubValue(e.extra);
  if (e.contexts) e.contexts = scrubValue(e.contexts);
  if (e.breadcrumbs) e.breadcrumbs = e.breadcrumbs.map((b) => scrubBreadcrumb(b)).filter((b): b is BreadcrumbLike => !!b);
  return e;
}

/** beforeBreadcrumb: console logs are dropped (they may print objects); http crumbs keep method, status and a bare URL. */
export function scrubBreadcrumb<B extends BreadcrumbLike>(b: B): B | null {
  if (b.category === 'console') return null;
  const out: B = { ...b };
  if (out.message) out.message = scrubText(out.message);
  if (out.data) {
    const d = { ...out.data };
    if (typeof d.url === 'string') d.url = scrubUrl(d.url);
    if (typeof d.to === 'string') d.to = scrubUrl(d.to);
    if (typeof d.from === 'string') d.from = scrubUrl(d.from);
    delete d.request_body;
    delete d.response_body;
    out.data = scrubValue(d);
  }
  return out;
}
