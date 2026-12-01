/** Calendar math on ISO dates ("2026-12-01") without a date library and without time-zone shifts (UTC only). */

const pad = (n: number) => String(n).padStart(2, '0');

export function isoDate(d: Date): string {
  return `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;
}

/** First and last day of the month of `iso`, shifted by `delta` months. */
export function monthRange(iso: string, delta = 0): { from: string; to: string; year: number; month: number } {
  const [y, m] = iso.split('-').map(Number);
  const first = new Date(Date.UTC(y, m - 1 + delta, 1));
  const last = new Date(Date.UTC(first.getUTCFullYear(), first.getUTCMonth() + 1, 0));
  return { from: isoDate(first), to: isoDate(last), year: first.getUTCFullYear(), month: first.getUTCMonth() + 1 };
}

/** Every day from `from` to `to` inclusive. */
export function daysBetween(from: string, to: string): string[] {
  const out: string[] = [];
  const [y, m, d] = from.split('-').map(Number);
  const cur = new Date(Date.UTC(y, m - 1, d));
  while (isoDate(cur) <= to && out.length < 400) {
    out.push(isoDate(cur));
    cur.setUTCDate(cur.getUTCDate() + 1);
  }
  return out;
}

/** "Today" on the device as an ISO date in the given IANA zone (the company's), falling back to the device zone. */
export function todayIn(timeZone?: string): string {
  try {
    return new Intl.DateTimeFormat('en-CA', { timeZone, year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date());
  } catch {
    return isoDate(new Date(Date.now() - new Date().getTimezoneOffset() * 60000));
  }
}
