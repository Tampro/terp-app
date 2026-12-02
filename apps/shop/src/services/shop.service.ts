/**
 * Homeplus Express storefront (store-service PublicShopController, no auth) + membership / addresses (member-service,
 * customer token). DTOs checked in terp-be 2026-12-01; every field optional. Price and "sold out" are per store, so every
 * catalogue call carries the selected storeId. Image URLs are signed and expire (imagesExpireAt, epoch ms).
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';
import { PRIVACY_VERSION, SHOP_SLUG, TERMS_VERSION } from '@/lib/config';

const pub = (path: string) => `/v1/public/shop/${encodeURIComponent(SHOP_SLUG)}${path}`;
const me = (path = '') => `/v1/shop/${encodeURIComponent(SHOP_SLUG)}/me${path}`;
const enc = encodeURIComponent;

// ------------------------------------------------------------------ stores

export interface PublicStore {
  id?: string;
  code?: string;
  name?: string;
  address?: string | null;
  lat?: number | string | null;
  lon?: number | string | null;
  phone?: string | null;
  timeZone?: string | null;
  orderStart?: string | null;
  orderEnd?: string | null;
  deliveryFee?: number | string | null;
  freeDeliveryThreshold?: number | string | null;
  minOrderAmount?: number | string | null;
}

export interface ResolveResult {
  store?: PublicStore;
  /** false = the store is closed now (still returned); opensAt = next opening */
  orderableNow?: boolean;
  opensAt?: string | null;
}

// ------------------------------------------------------------------ catalogue

export interface ItemRow {
  itemId?: string;
  name?: string;
  sku?: string;
  categoryId?: string;
  salePrice?: number | string;
  purchaseLimitQty?: number | null;
  soldOut?: boolean;
  /** 19+ (alcohol): cart / order refuse it (ORD_029) until the customer is age-verified (FR-COM-003) */
  is19Plus?: boolean;
  mainImageUrl?: string | null;
}

export interface ItemPage extends IPage<ItemRow> {
  imagesExpireAt?: number;
}

export interface ItemDetail {
  item?: ItemRow;
  shortDescription?: string | null;
  description?: string | null;
  imageUrls?: string[];
  imagesExpireAt?: number;
}

export interface Category {
  id?: string;
  name?: string;
  color?: string | null;
}

export interface Banner {
  id?: string;
  title?: string | null;
  imageUrl?: string | null;
  /** CATEGORY / ITEM / URL */
  linkType?: string | null;
  linkTarget?: string | null;
}

export interface Theme {
  id?: string;
  name?: string;
  /** null without a storeId */
  items?: ItemRow[] | null;
}

export interface Home {
  banners?: Partial<Record<'HOME_MAIN' | 'HOME_PARTNER', Banner[]>>;
  themes?: Partial<Record<'THEME_TOP' | 'THEME_BOTTOM', Theme[]>>;
  supportSlug?: string | null;
}

/** Storefront shop category (Back Office › Express storefront): MENU = sub-pages (Best, new items, …), THEME_* = home rows. */
export interface ShopCategory {
  id?: string;
  name?: string;
  placement?: 'MENU' | 'THEME_TOP' | 'THEME_BOTTOM';
}

export interface SearchResult {
  query?: string;
  /** typo / synonym corrected query actually used */
  effectiveQuery?: string;
  items?: ItemPage;
}

export interface PopularKeywords {
  computedAt?: string;
  keywords?: { rank?: number; keyword?: string; pinned?: boolean }[];
}

/** No auth. STO_010 = no store delivers to this point, STO_001 = store not of this shop / inactive, STO_017 = not on sale here. */
export const ShopApi = {
  resolve: (lat: number, lon: number) => api.request<ResolveResult>(withQuery(pub('/resolve'), { lat, lon }), { auth: false }),
  home: (storeId?: string) => api.request<Home>(withQuery(pub('/home'), { storeId }), { auth: false }),
  categories: () => api.request<Category[]>(pub('/categories'), { auth: false }),
  items: (storeId: string, params: { categoryId?: string; keyword?: string; page?: number; size?: number }) =>
    api.request<ItemPage>(withQuery(pub(`/stores/${enc(storeId)}/items`), { ...params, size: params.size ?? 20 }), { auth: false }),
  item: (storeId: string, itemId: string) => api.request<ItemDetail>(pub(`/stores/${enc(storeId)}/items/${enc(itemId)}`), { auth: false }),
  search: (storeId: string, q: string, page = 0) =>
    api.request<SearchResult>(withQuery(pub(`/stores/${enc(storeId)}/search`), { q, page, size: 20 }), { auth: false }),
  shopCategories: (placement: 'MENU' | 'THEME_TOP' | 'THEME_BOTTOM' = 'MENU') =>
    api.request<ShopCategory[]>(withQuery(pub('/shop-categories'), { placement }), { auth: false }),
  /** In the category's order, only items on sale at the store; STO_026 = category switched off / deleted. */
  shopCategoryItems: (storeId: string, id: string) =>
    api.request<ItemRow[]>(pub(`/stores/${enc(storeId)}/shop-categories/${enc(id)}/items`), { auth: false }),
  popularKeywords: () => api.request<PopularKeywords>(pub('/popular-keywords'), { auth: false }),
};

// ------------------------------------------------------------------ membership + addresses (customer token)

export interface Member {
  customerId?: string;
  shopSlug?: string;
  status?: string;
  joinedAt?: string;
  marketingAgreed?: boolean;
  /** passed the (interim) 19+ age verification */
  ageVerified?: boolean;
}

export interface Address {
  id?: string;
  label?: string;
  recipientName?: string;
  phone?: string;
  postcode?: string;
  address1?: string;
  address2?: string | null;
  lat?: number | string;
  lon?: number | string;
  deliveryNote?: string | null;
  isDefault?: boolean;
  servingStore?: { id?: string; name?: string; orderableNow?: boolean; opensAt?: string | null } | null;
}

/**
 * MEM_004 = not a member (show the join screen), MEM_002 already a member, MEM_003 left < 5 days ago,
 * MEM_005 consents missing, MEM_006 shop unavailable.
 */
export const MemberApi = {
  get: () => api.request<Member>(me()),
  join: (marketingAgreed: boolean) =>
    api.request<Member>(me(), {
      method: 'POST',
      body: { termsAgreed: true, privacyAgreed: true, marketingAgreed, termsVersion: TERMS_VERSION, privacyVersion: PRIVACY_VERSION },
    }),
  addresses: () => api.request<Address[]>(me('/addresses')),
  /**
   * Interim 19+ verification (member-service stub, terp-be #140): marks me verified without a real check; MEM_009 where the
   * stub is off (production). TODO(assumption): the real identity-verification flow replaces it behind the same field.
   */
  verifyAge: () => api.request<Member>(me('/age-verification'), { method: 'POST' }),
};

/** Address form (member-service AddressForm); lat / lon come from the phone's location (no geocoding API). */
export interface AddressInput {
  label: string;
  recipientName: string;
  phone: string;
  postcode: string;
  address1: string;
  address2?: string;
  lat: number;
  lon: number;
  deliveryNote?: string;
  isDefault?: boolean;
}

/** At most 10 addresses (MEM_008); the first is default; deleting the default promotes the newest; MEM_007 = not mine. */
export const AddressApi = {
  add: (form: AddressInput) => api.request<Address>(me('/addresses'), { method: 'POST', body: form }),
  update: (id: string, form: AddressInput) => api.request<Address>(me(`/addresses/${enc(id)}`), { method: 'PUT', body: form }),
  makeDefault: (id: string) => api.request<Address>(me(`/addresses/${enc(id)}/default`), { method: 'PUT' }),
  remove: (id: string) => api.request<null>(me(`/addresses/${enc(id)}`), { method: 'DELETE' }),
};
