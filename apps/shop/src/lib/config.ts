/**
 * Shop app settings (Spec: terp-be docs/specs/customer-realm.md, deploy/keycloak/erp-customer-realm.json, checked 2026-12-01).
 * EXPO_PUBLIC_* values are public by design: no secret here (the client is public + PKCE).
 */
export const API_URL = process.env.EXPO_PUBLIC_API_URL ?? 'http://localhost:18080/api';

/** Keycloak is called directly (not through the gateway), like terp-web shop-auth. Emulator: http://10.0.2.2:18180. */
export const KEYCLOAK_URL = process.env.EXPO_PUBLIC_KEYCLOAK_URL ?? 'http://localhost:18180';
export const REALM_BASE = `${KEYCLOAK_URL}/realms/erp-customer/protocol/openid-connect`;

/** Public client with PKCE S256; its only redirect URI is homeplus-express://callback (so login needs a dev build, not Expo Go). */
export const CLIENT_ID = 'erp-shop-app';
export const REDIRECT_URI = 'homeplus-express://callback';

export const SHOP_SLUG = process.env.EXPO_PUBLIC_SHOP_SLUG ?? 'homeplus-express';

/** TODO(assumption): same versions as terp-web shop-auth.config.ts ("confirm with PO"). */
export const TERMS_VERSION = '2026-11';
export const PRIVACY_VERSION = '2026-11';
