/**
 * C-13 reviews and questions (order-service CustomerReviewController / CustomerInquiryController, checked in terp-be
 * 2026-12-02). Every call needs a shop member (404 ORD_001 otherwise), the item lists included.
 * Reviews: one per item of a DELIVERED order within 30 days (REV_001..004), content 10–1000, edit once within 7 days
 * (REV_005), not while hidden (REV_006), banned words REV_009. Questions: ONE_TO_ONE (category + title) or PRODUCT
 * (store + item, body ≤ 1000, secret); edit / delete only while OPEN (INQ_002), at most 20 open (INQ_003), banned words INQ_011.
 * Not here (backend gaps, plan C-13): "items I can still review", review photos, report / like.
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';
import { SHOP_SLUG } from '@/lib/config';

const shop = (path: string) => `/v1/shop/${encodeURIComponent(SHOP_SLUG)}${path}`;
const enc = encodeURIComponent;

export const REVIEW_MIN = 10;
export const REVIEW_MAX = 1000;
export const QUESTION_MAX = 2000;
export const PRODUCT_QUESTION_MAX = 1000;
export const TITLE_MAX = 100;

export type ReviewSort = 'NEWEST' | 'HIGHEST' | 'LOWEST';

export interface Review {
  id?: string;
  itemId?: string;
  itemName?: string;
  /** author only */
  orderNo?: string | null;
  rating?: number;
  content?: string;
  /** masked, e.g. H** */
  author?: string;
  status?: 'VISIBLE' | 'HIDDEN';
  /** author only */
  hideReason?: string | null;
  edited?: boolean;
  boughtAgain?: boolean;
  createdDate?: string;
}

export interface ReviewSummary {
  average?: number | string;
  count?: number;
  countByRating?: Record<string, number>;
}

export type InquiryKind = 'ONE_TO_ONE' | 'PRODUCT';
export type InquiryCategory = 'ORDER' | 'DELIVERY' | 'CLAIM' | 'PRODUCT' | 'OTHER';
export const CATEGORIES: InquiryCategory[] = ['ORDER', 'DELIVERY', 'CLAIM', 'PRODUCT', 'OTHER'];

export interface Inquiry {
  id?: string;
  kind?: InquiryKind;
  category?: InquiryCategory | null;
  orderNo?: string | null;
  storeId?: string | null;
  itemId?: string | null;
  itemName?: string | null;
  title?: string | null;
  body?: string;
  secret?: boolean;
  status?: 'OPEN' | 'ANSWERED';
  hidden?: boolean;
  answer?: string | null;
  answeredAt?: string | null;
  createdDate?: string;
  /** signed, short-lived; viewUrl null when media is unavailable */
  photos?: { id?: string; fileName?: string; viewUrl?: string | null }[];
}

/** A public product question: body / answer null on someone else's secret one. */
export interface Question {
  id?: string;
  authorName?: string;
  secret?: boolean;
  body?: string | null;
  status?: 'OPEN' | 'ANSWERED';
  answer?: string | null;
  createdDate?: string;
}

export interface AskForm {
  kind: InquiryKind;
  category?: InquiryCategory;
  title?: string;
  body: string;
  orderNo?: string;
  storeId?: string;
  itemId?: string;
  secret?: boolean;
}

export const ReviewApi = {
  write: (form: { orderNo: string; itemId: string; rating: number; content: string }) =>
    api.request<Review>(shop('/reviews'), { method: 'POST', body: form }),
  mine: (page: number) => api.request<IPage<Review>>(withQuery(shop('/reviews/me'), { page, size: 20 })),
  edit: (id: string, form: { rating: number; content: string }) =>
    api.request<Review>(shop(`/reviews/${enc(id)}`), { method: 'PUT', body: form }),
  remove: (id: string) => api.request<null>(shop(`/reviews/${enc(id)}`), { method: 'DELETE' }),
  forItem: (itemId: string, page: number, sort: ReviewSort = 'NEWEST', size = 20) =>
    api.request<{ summary?: ReviewSummary; reviews?: IPage<Review> }>(
      withQuery(shop(`/items/${enc(itemId)}/reviews`), { page, size, sort }),
    ),
};

export const InquiryApi = {
  ask: (form: AskForm) => api.request<Inquiry>(shop('/inquiries'), { method: 'POST', body: form }),
  mine: (page: number) => api.request<IPage<Inquiry>>(withQuery(shop('/inquiries'), { page, size: 20 })),
  get: (id: string) => api.request<Inquiry>(shop(`/inquiries/${enc(id)}`)),
  remove: (id: string) => api.request<null>(shop(`/inquiries/${enc(id)}`), { method: 'DELETE' }),
  questions: (itemId: string, page: number, size = 20) =>
    api.request<IPage<Question>>(withQuery(shop(`/items/${enc(itemId)}/questions`), { page, size })),
};

/** Client checks mirroring the backend form limits; returns an i18n key or null. */
export function reviewProblem(rating: number, content: string): 'rv.pickRating' | 'rv.tooShort' | null {
  if (rating < 1 || rating > 5) return 'rv.pickRating';
  if (content.trim().length < REVIEW_MIN) return 'rv.tooShort';
  return null;
}
