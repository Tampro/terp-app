/**
 * Cart, N+1, orders, payment, mileage (order-service customer controllers, customer token). Checked in terp-be 2026-12-02;
 * every field optional, BigDecimal as number | string. The cart is per store. No separate quote endpoint: the cart with
 * couponCode / usePoints IS the preview (a refused coupon / points comes back as couponError / pointsError, not thrown).
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';
import { SHOP_SLUG } from '@/lib/config';

const shop = (path: string) => `/v1/shop/${encodeURIComponent(SHOP_SLUG)}${path}`;
const enc = encodeURIComponent;
type Money = number | string;

export interface CartLine {
  itemId?: string;
  name?: string;
  salePrice?: Money;
  quantity?: number;
  lineTotal?: Money;
  purchaseLimitQty?: number | null;
  soldOut?: boolean;
  /** false = not on sale any more at this store: left out of the totals */
  available?: boolean;
  keep?: boolean;
  promoId?: string | null;
  promoName?: string | null;
  /** 2 = "2+1" */
  buyQty?: number | null;
  promoDiscount?: Money | null;
}

export interface Cart {
  storeId?: string;
  lines?: CartLine[];
  subtotal?: Money;
  promoDiscount?: Money;
  /** coupon discount */
  discount?: Money;
  couponCode?: string | null;
  /** CPN_007..011 when the previewed coupon is refused */
  couponError?: string | null;
  pointsUsed?: Money;
  /** MIL_003..006 when the previewed points are refused */
  pointsError?: string | null;
  deliveryFee?: Money;
  bagFee?: Money;
  bagRequested?: boolean;
  total?: Money;
  minOrderAmount?: Money;
  minimumReached?: boolean;
  freeDeliveryThreshold?: Money;
  orderableNow?: boolean;
  opensAt?: string | null;
}

export interface PlusOne {
  id?: string;
  name?: string;
  buyQty?: number;
  endsAt?: string;
  itemIds?: string[];
}

export type OrderStatus = 'PENDING_PAYMENT' | 'PAID' | 'PAYMENT_FAILED' | 'CANCELLED' | 'EXPIRED' | 'REFUNDED';
export type DeliveryStatus = 'READY' | 'ASSIGNED' | 'PICKED_UP' | 'DELIVERED' | 'CANCELLED';

export interface OrderLine {
  itemId?: string;
  name?: string;
  unitPrice?: Money;
  quantity?: number;
  lineTotal?: Money;
  cancelledQuantity?: number;
  promoDiscount?: Money | null;
}

export interface Order {
  id?: string;
  orderNo?: string;
  status?: OrderStatus;
  failureReason?: string | null;
  storeId?: string;
  storeName?: string;
  substitution?: 'ALLOW' | 'DENY';
  lines?: OrderLine[];
  subtotal?: Money;
  promoDiscount?: Money;
  discount?: Money;
  couponCode?: string | null;
  pointsUsed?: number;
  deliveryFee?: Money;
  bagFee?: Money;
  adjustedAmount?: Money | null;
  /** amount to pay */
  total?: Money;
  recipientName?: string;
  phone?: string;
  address1?: string;
  address2?: string | null;
  note?: string | null;
  createdDate?: string;
  paidAt?: string | null;
  cancelledAt?: string | null;
  refundedAt?: string | null;
  /** null before payment */
  deliveryStatus?: DeliveryStatus | null;
  deliveryStatusAt?: string | null;
}

export interface PlaceForm {
  addressId: string;
  substitution: 'ALLOW' | 'DENY';
  note?: string;
  couponCode?: string;
  usePoints?: number;
}

/** Real payment start (Smartro): form parameters for the PG SDK. Mobile SDK flow is not available yet (G-09). */
export interface PreparedPayment {
  moid?: string;
  status?: string;
  formParams?: Record<string, string>;
}

const cartPath = (storeId: string, rest = '') => shop(`/stores/${enc(storeId)}/cart${rest}`);

/**
 * Cart: ORD_001 not a member, ORD_002 over the purchase limit, ORD_003 not on sale here, ORD_004 > 100 lines,
 * ORD_005 store not of the shop, ORD_006 not in the cart, ORD_007 a service is down. Quantity 1..99.
 */
export const CartApi = {
  get: (storeId: string, preview?: { couponCode?: string; usePoints?: number }) =>
    api.request<Cart>(withQuery(cartPath(storeId), { couponCode: preview?.couponCode || undefined, usePoints: preview?.usePoints || undefined })),
  /** Creates the line or replaces its quantity. */
  setQty: (storeId: string, itemId: string, quantity: number) =>
    api.request<Cart>(cartPath(storeId, `/items/${enc(itemId)}`), { method: 'PUT', body: { quantity } }),
  remove: (storeId: string, itemId: string) => api.request<Cart>(cartPath(storeId, `/items/${enc(itemId)}`), { method: 'DELETE' }),
  bag: (storeId: string, bagRequested: boolean) => api.request<Cart>(cartPath(storeId, '/bag'), { method: 'PUT', body: { bagRequested } }),
  plusOne: (storeId: string) => api.request<PlusOne[]>(shop(`/stores/${enc(storeId)}/plus-one`)),
};

/**
 * Orders: ORD_008 empty cart, ORD_009 an item is no longer available, ORD_010 minimum not reached, ORD_011 store closed,
 * ORD_012 address not yours, ORD_013 address not served, ORD_014 an order already waits for payment, CPN_007..012, MIL_003..006.
 * Cancel only before payment (ORD_017 for a paid order). Unpaid orders expire after 15 minutes.
 */
export const OrderApi = {
  place: (storeId: string, form: PlaceForm) => api.request<Order>(shop(`/stores/${enc(storeId)}/orders`), { method: 'POST', body: form }),
  list: (page: number) => api.request<IPage<Order>>(withQuery(shop('/orders'), { page, size: 20 })),
  get: (orderNo: string) => api.request<Order>(shop(`/orders/${enc(orderNo)}`)),
  cancel: (orderNo: string) => api.request<Order>(shop(`/orders/${enc(orderNo)}/cancel`), { method: 'POST' }),
  /** Real payment (Smartro). ORD_016 not pending, ORD_028 refused / payment service down. */
  preparePayment: (orderNo: string) =>
    api.request<PreparedPayment>(shop(`/orders/${enc(orderNo)}/payments`), { method: 'POST', body: { method: 'CARD' } }),
  /** Sandbox payment (backend flag erp.order.payment-sandbox, on by default in dev; 404 ORD_018 when off). Dev builds only. */
  sandboxPay: (orderNo: string, outcome: 'APPROVED' | 'DECLINED') =>
    api.request<Order>(shop(`/orders/${enc(orderNo)}/pay`), { method: 'POST', body: { outcome } }),
  mileage: () => api.request<{ balance?: number; expiringSoon?: number }>(shop('/mileage')),
};

/** The "+" button limit: 99 or the item's purchase limit. */
export const maxQty = (line: Pick<CartLine, 'purchaseLimitQty'>) => Math.min(99, line.purchaseLimitQty ?? 99);

/** Points must be a multiple of 10 (MIL_004) and not more than the balance (MIL_005). */
export function normalizePoints(input: string, balance: number): number {
  const n = Math.floor(Number(input.replace(/[^\d]/g, '')) || 0);
  return Math.max(0, Math.min(n - (n % 10), balance - (balance % 10)));
}
