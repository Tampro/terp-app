/**
 * Returns, exchanges, grade, mileage, leaving the shop (order-service / member-service customer endpoints, checked in
 * terp-be 2026-12-02). Returns / exchanges exist per order only (no detail, no cancel, no "my returns" list), only for a
 * DELIVERED order within the return window (30 days, Asia/Seoul).
 */
import { withQuery } from '@terp/core';

import { api } from '@/lib/api';
import { SHOP_SLUG } from '@/lib/config';

const shop = (path: string) => `/v1/shop/${encodeURIComponent(SHOP_SLUG)}${path}`;
const enc = encodeURIComponent;
type Money = number | string;

/** CHANGE_OF_MIND carries the pick-up fee (returns) and is refused for exchanges (EXC_001). */
export type AftersaleReason = 'CHANGE_OF_MIND' | 'DEFECT' | 'WRONG_ITEM';
export const REASONS: AftersaleReason[] = ['CHANGE_OF_MIND', 'DEFECT', 'WRONG_ITEM'];

export interface AftersaleForm {
  reason: AftersaleReason;
  note?: string;
  lines: { itemId: string; quantity: number }[];
}

export type ReturnStatus = 'REQUESTED' | 'APPROVED' | 'REJECTED' | 'COMPLETED';
export type ExchangeStatus = 'REQUESTED' | 'APPROVED' | 'REJECTED' | 'RECEIVED' | 'DISPATCHED' | 'DELIVERY_FAILED' | 'COMPLETED' | 'CONVERTED';

export interface ReturnRow {
  id?: string;
  returnNo?: string;
  status?: ReturnStatus;
  reason?: AftersaleReason;
  note?: string | null;
  rejectNote?: string | null;
  goodsAmount?: Money;
  pickupFee?: Money;
  /** refundShare − pickupFee, paid when COMPLETED */
  refundAmount?: Money;
  pointsBack?: number;
  createdDate?: string;
  lines?: { itemId?: string; name?: string; quantity?: number }[];
}

export interface ExchangeRow {
  id?: string;
  exchangeNo?: string;
  status?: ExchangeStatus;
  reason?: AftersaleReason;
  note?: string | null;
  rejectNote?: string | null;
  createdDate?: string;
  lines?: { itemId?: string; name?: string; quantity?: number }[];
}

export type Grade = 'FAMILY' | 'SILVER' | 'GOLD' | 'VIP';

export interface MyGrade {
  month?: string;
  grade?: Grade;
  thresholds?: { grade?: Grade; minSpend?: Money; minOrders?: number }[];
  /** last month + this month so far: decides next month's grade */
  running?: { spend?: Money; orders?: number };
  /** null at VIP */
  next?: { grade?: Grade; spendMissing?: Money; ordersMissing?: number } | null;
}

export type MileageType = 'EARN' | 'USE' | 'RELEASE' | 'EXPIRE' | 'ADJUST' | 'RETURN' | 'CLAWBACK';

export interface MileageAccount {
  balance?: number;
  /** expiring within 30 days */
  expiringSoon?: number;
  entries?: { id?: string; type?: MileageType; points?: number; orderNo?: string | null; reason?: string | null; createdDate?: string }[];
  totalEntries?: number;
}

/**
 * RET_001 not delivered, RET_002 past the return window, RET_003 item / quantity not returnable, RET_004 nothing left
 * after the fee, RET_005 a return already in progress; EXC_001 change of mind (use a return), EXC_002 quantity left,
 * EXC_003 an open exchange exists; ORD_018 not your order.
 */
export const AftersaleApi = {
  returns: (orderNo: string) => api.request<ReturnRow[]>(shop(`/orders/${enc(orderNo)}/returns`)),
  requestReturn: (orderNo: string, form: AftersaleForm) =>
    api.request<ReturnRow>(shop(`/orders/${enc(orderNo)}/returns`), { method: 'POST', body: form }),
  exchanges: (orderNo: string) => api.request<ExchangeRow[]>(shop(`/orders/${enc(orderNo)}/exchanges`)),
  requestExchange: (orderNo: string, form: AftersaleForm) =>
    api.request<ExchangeRow>(shop(`/orders/${enc(orderNo)}/exchanges`), { method: 'POST', body: form }),
  grade: () => api.request<MyGrade>(shop('/me/grade')),
  mileage: (page: number, size = 20) => api.request<MileageAccount>(withQuery(shop('/mileage'), { page, size })),
  /** Leaves the shop: membership kept as LEFT (consent history), the account itself stays; rejoin after 5 days (MEM_003). */
  leave: () => api.request<null>(shop('/me'), { method: 'DELETE' }),
};

/** Lines the customer picked with a quantity > 0 (capped by what was ordered minus cancelled). */
export function pickedLines(
  order: { lines?: { itemId?: string; quantity?: number; cancelledQuantity?: number }[] },
  picked: Record<string, number>,
): { itemId: string; quantity: number }[] {
  return (order.lines ?? [])
    .filter((l) => l.itemId && (picked[l.itemId] ?? 0) > 0)
    .map((l) => ({
      itemId: l.itemId as string,
      quantity: Math.min(picked[l.itemId as string], Math.max(0, (l.quantity ?? 0) - (l.cancelledQuantity ?? 0))),
    }))
    .filter((l) => l.quantity > 0);
}
