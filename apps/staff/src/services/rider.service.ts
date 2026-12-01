/**
 * Rider (delivery-service RiderDeliveryController, DELIVERY_RIDE): deliveries assigned to me. Checked in terp-be 2026-12-01.
 * READY → ASSIGNED → PICKED_UP → DELIVERED; Back Office may cancel before pick-up. The rider only picks up (ASSIGNED) and
 * delivers (PICKED_UP): no "failed" action yet (G-12). DLV_001 not mine / not found, DLV_005 wrong status,
 * DLV_006 changed at the same time (reload), DLV_003 order service down.
 */
import { withQuery, type IPage } from '@terp/core';
import type { TranslationKey } from '@terp/i18n';

import { api } from '@/lib/api';

export type DeliveryStatus = 'READY' | 'ASSIGNED' | 'PICKED_UP' | 'DELIVERED' | 'CANCELLED';

export interface Delivery {
  id?: string;
  orderId?: string;
  orderNo?: string;
  storeId?: string;
  status?: DeliveryStatus;
  riderName?: string | null;
  createdDate?: string;
  assignedAt?: string | null;
  pickedUpAt?: string | null;
  deliveredAt?: string | null;
  cancelledAt?: string | null;
  cancelReason?: string | null;
  /** set when the delivery belongs to an exchange, null = the order's own delivery */
  exchangeId?: string | null;
}

export interface Destination {
  storeName?: string | null;
  recipientName?: string | null;
  /** plain for the rider (masked only in Back Office) */
  phone?: string | null;
  postcode?: string | null;
  address1?: string | null;
  address2?: string | null;
  lat?: number | string | null;
  lon?: number | string | null;
  deliveryNote?: string | null;
  note?: string | null;
  total?: number | string | null;
  lines?: { name?: string; quantity?: number }[];
}

export interface DeliveryDetail {
  delivery?: Delivery;
  destination?: Destination;
}

export const STATUS_KEY: Record<DeliveryStatus, TranslationKey> = {
  READY: 'rider.status.READY',
  ASSIGNED: 'rider.status.ASSIGNED',
  PICKED_UP: 'rider.status.PICKED_UP',
  DELIVERED: 'rider.status.DELIVERED',
  CANCELLED: 'rider.status.CANCELLED',
};

const enc = encodeURIComponent;

export const RiderApi = {
  list: (page: number, status?: DeliveryStatus) =>
    api.request<IPage<Delivery>>(withQuery('/v1/delivery/my-deliveries', { status, page, size: 20 })),
  detail: (id: string) => api.request<DeliveryDetail>(`/v1/delivery/my-deliveries/${enc(id)}`),
  pickUp: (id: string) => api.request<Delivery>(`/v1/delivery/my-deliveries/${enc(id)}/pick-up`, { method: 'POST' }),
  deliver: (id: string) => api.request<Delivery>(`/v1/delivery/my-deliveries/${enc(id)}/deliver`, { method: 'POST' }),
};

/** What the rider can do next, from the status. */
export function nextAction(status?: DeliveryStatus): 'pickUp' | 'deliver' | null {
  return status === 'ASSIGNED' ? 'pickUp' : status === 'PICKED_UP' ? 'deliver' : null;
}

/** Map link: https only (opens the browser / maps app). Null when there are no coordinates. */
export function mapUrl(d?: Destination): string | null {
  // Number(null) is 0: a missing coordinate must not become 0
  if (d?.lat == null || d?.lon == null || d.lat === '' || d.lon === '') return null;
  const lat = Number(d.lat);
  const lon = Number(d.lon);
  if (!Number.isFinite(lat) || !Number.isFinite(lon) || (lat === 0 && lon === 0)) return null;
  return `https://www.google.com/maps/search/?api=1&query=${lat},${lon}`;
}

/** tel: link with only dialable characters. */
export function telUrl(phone?: string | null): string | null {
  const p = (phone ?? '').replace(/[^\d+]/g, '');
  return p.length >= 3 ? `tel:${p}` : null;
}
