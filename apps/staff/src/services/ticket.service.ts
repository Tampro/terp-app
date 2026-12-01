/**
 * S-15 my support tickets (support-service TicketController, checked 2026-12-02). With only SUPPORT_TICKET_VIEW_OWN /
 * MANAGE_OWN (role EMPLOYEE) the backend returns the tickets I created or that carry my e-mail; others are 404 SUP_004.
 * Creating a ticket needs a categoryId, and /ticket-categories needs SUPPORT_TICKET_VIEW: an EMPLOYEE cannot create from
 * the app yet (backend gap, plan G-23). Descriptions / replies are sanitized HTML: shown as text, sent as escaped <p>.
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';

export type TicketStatus = 'IN_PROGRESS' | 'ON_HOLD' | 'CLOSED';

export interface TicketRow {
  id?: string;
  ticketNumber?: string;
  categoryName?: string | null;
  subject?: string;
  status?: TicketStatus;
  createdDate?: string;
  updatedDate?: string;
}

export interface TicketReply {
  id?: string;
  senderType?: 'STAFF' | 'CUSTOMER';
  senderName?: string | null;
  description?: string;
  createdDate?: string;
}

export interface TicketDetail {
  ticket?: TicketRow;
  description?: string;
  /** oldest first */
  replies?: TicketReply[];
}

const enc = encodeURIComponent;

export const TicketApi = {
  list: (page: number) => api.request<IPage<TicketRow>>(withQuery('/v1/support/tickets', { page, size: 20 })),
  get: (id: string) => api.request<TicketDetail>(`/v1/support/tickets/${enc(id)}`),
  /** SUP_006 on a closed ticket. */
  reply: (id: string, text: string) =>
    api.request<unknown>(`/v1/support/tickets/${enc(id)}/replies`, { method: 'POST', body: { description: textToHtml(text) } }),
};

/** Plain text → escaped HTML paragraphs (never send raw user text as HTML). */
export function textToHtml(text: string): string {
  const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  return text
    .trim()
    .split(/\n{2,}/)
    .map((p) => `<p>${esc(p).replace(/\n/g, '<br>')}</p>`)
    .join('');
}

/** Sanitized HTML from the backend → plain text for display. */
export function htmlToText(html?: string | null): string {
  if (!html) return '';
  return html
    .replace(/<(script|style)\b[^>]*>[\s\S]*?<\/\1>/gi, '')
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/(p|div|li|h\d)>/gi, '\n')
    .replace(/<[^>]+>/g, '')
    .replace(/&nbsp;/g, ' ')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, '&')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}
