import type { TranslationKey } from '@terp/i18n';
import type { Theme } from '@terp/ui';

import type { DeliveryStatus, OrderStatus } from '@/services/order.service';

export const ORDER_STATUS_KEY: Record<OrderStatus, TranslationKey> = {
  PENDING_PAYMENT: 'ord.status.PENDING_PAYMENT',
  PAID: 'ord.status.PAID',
  PAYMENT_FAILED: 'ord.status.PAYMENT_FAILED',
  CANCELLED: 'ord.status.CANCELLED',
  EXPIRED: 'ord.status.EXPIRED',
  REFUNDED: 'ord.status.REFUNDED',
};

/** Delivery statuses reuse the rider texts (same backend enum). */
export const DELIVERY_STATUS_KEY: Record<DeliveryStatus, TranslationKey> = {
  READY: 'rider.status.READY',
  ASSIGNED: 'rider.status.ASSIGNED',
  PICKED_UP: 'rider.status.PICKED_UP',
  DELIVERED: 'rider.status.DELIVERED',
  CANCELLED: 'rider.status.CANCELLED',
};

export function statusColor(s: OrderStatus | undefined, theme: Theme): string {
  if (s === 'PAID') return theme.colors.success;
  if (s === 'PENDING_PAYMENT') return theme.colors.warning;
  if (s === 'PAYMENT_FAILED') return theme.colors.danger;
  return theme.colors.textMuted;
}

/** The customer can cancel only before payment (ORD_017 otherwise). */
export const canCancel = (s?: OrderStatus) => s === 'PENDING_PAYMENT' || s === 'PAYMENT_FAILED';
export const canPay = (s?: OrderStatus) => s === 'PENDING_PAYMENT';
