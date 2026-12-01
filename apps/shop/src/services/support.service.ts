/**
 * C-19 customer centre = the company's public support portal (support-service PublicSupportController, no token, checked
 * in terp-be 2026-12-02). The portal slug comes from the storefront home (`supportSlug`, null while the portal is off).
 * Texts (FAQ answers, pages) are sanitized HTML: shown as text. SUP_009 = portal off / unknown slug, SUP_026 = no page.
 * The app's own customer-service channel is the 1:1 question (C-13), so the portal's public ticket form is not used.
 * Notices are not in the portal (plan G-21).
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';

const pub = (slug: string, path = '') => `/v1/public/support/${encodeURIComponent(slug)}${path}`;

export interface PortalPageRow {
  id?: string;
  title?: string;
  slug?: string;
  description?: string | null;
  /** legal / footer link */
  showInFooter?: boolean;
}

export interface Portal {
  slug?: string;
  brandName?: string;
  content?: {
    supportInformation?: {
      responseTime?: string | null;
      openingHours?: string | null;
      closingHours?: string | null;
      phoneSupport?: string | null;
      businessHours?: { day?: string; open?: boolean }[] | null;
    } | null;
    contactInformation?: { address?: string | null; phone?: string | null; email?: string | null } | null;
  } | null;
  pages?: PortalPageRow[];
}

export interface Faq {
  id?: string;
  title?: string;
  /** sanitized HTML */
  description?: string;
}

export const SupportApi = {
  portal: (slug: string) => api.request<Portal>(pub(slug), { auth: false }),
  faqs: (slug: string, keyword: string | undefined, page: number) =>
    api.request<IPage<Faq>>(withQuery(pub(slug, '/faqs'), { keyword: keyword || undefined, page, size: 20 }), { auth: false }),
  page: (slug: string, pageSlug: string) =>
    api.request<{ page?: PortalPageRow; contents?: string }>(pub(slug, `/pages/${encodeURIComponent(pageSlug)}`), { auth: false }),
};

/** Digits / + only, for a tel: link (null when nothing dialable is left). */
export function telUrl(phone?: string | null): string | null {
  const d = (phone ?? '').replace(/[^\d+]/g, '');
  return d.length >= 3 ? `tel:${d}` : null;
}

/** Days the centre is open, in the portal's order, as i18n day keys (MONDAY → day.MONDAY). */
export function openDays(days?: { day?: string; open?: boolean }[] | null): string[] {
  return (days ?? []).filter((d) => d.open && d.day).map((d) => String(d.day).toUpperCase());
}
