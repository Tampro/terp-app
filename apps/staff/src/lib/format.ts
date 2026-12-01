import type { Language } from '@terp/i18n';

/**
 * Dates and times in the COMPANY time zone (settings system.defaultTimezone), never the phone's: same rule as the web.
 * LocalDate / LocalTime from the backend are already company-local and are only re-formatted; Instants are converted.
 */

const LOCALES: Record<Language, string> = { vi: 'vi-VN', en: 'en-GB', ko: 'ko-KR' };

/** "2026-12-01" → 01/12/2026 (vi), 01/12/2026 (en-GB), 2026. 12. 01. (ko). "-" when missing. */
export function formatDate(v: string | null | undefined, lang: Language): string {
  if (!v) return '-';
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(v);
  if (!m) return v;
  const d = new Date(Date.UTC(+m[1], +m[2] - 1, +m[3]));
  try {
    return new Intl.DateTimeFormat(LOCALES[lang], { timeZone: 'UTC', day: '2-digit', month: '2-digit', year: 'numeric' }).format(d);
  } catch {
    return `${m[3]}/${m[2]}/${m[1]}`;
  }
}

/** "08:30:00" → "08:30". */
export function formatTime(v: string | null | undefined): string {
  if (!v) return '-';
  const m = /^(\d{2}):(\d{2})/.exec(v);
  return m ? `${m[1]}:${m[2]}` : v;
}

/** Instant → date + time in the company zone; falls back to the device zone if the zone is unknown to Intl. */
export function formatInstant(v: string | null | undefined, lang: Language, timeZone?: string): string {
  if (!v) return '-';
  const d = new Date(v);
  if (Number.isNaN(d.getTime())) return v;
  const opts: Intl.DateTimeFormatOptions = {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  };
  try {
    return new Intl.DateTimeFormat(LOCALES[lang], { ...opts, timeZone }).format(d);
  } catch {
    return new Intl.DateTimeFormat(LOCALES[lang], opts).format(d);
  }
}

/** BigDecimal from JSON (number or string) → at most 2 decimals, no trailing zeros. */
export function formatAmount(v: number | string | null | undefined): string {
  if (v === null || v === undefined || v === '') return '-';
  const n = typeof v === 'number' ? v : Number(v);
  if (!Number.isFinite(n)) return String(v);
  return String(Math.round(n * 100) / 100);
}
