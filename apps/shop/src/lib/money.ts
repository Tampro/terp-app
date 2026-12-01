/**
 * Homeplus amounts are Korean won, whatever the company currency setting says (terp-web useWon, user decision
 * 2026-11-29): "₩12,000", no decimals. BigDecimal may arrive as a number or a string.
 */
export function formatWon(v: number | string | null | undefined): string {
  if (v === null || v === undefined || v === '') return '-';
  const n = typeof v === 'number' ? v : Number(v);
  if (!Number.isFinite(n)) return String(v);
  return `₩${Math.round(n).toLocaleString('en-US')}`;
}
