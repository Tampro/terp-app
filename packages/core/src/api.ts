/** Envelope returned by every ERP endpoint (ApiMessageDto). */
export interface ApiMessage<T> {
  result?: boolean;
  code?: string;
  data?: T;
  message?: string;
  traceId?: string;
  errors?: { field?: string; message?: string }[];
}

export class ApiError extends Error {
  constructor(
    public status: number,
    public code: string | undefined,
    message: string,
    public errors?: ApiMessage<unknown>['errors'],
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

/** List page (ResponseListDto): `page` is zero-based. */
export interface IPage<T> {
  content?: T[];
  page?: number;
  size?: number;
  totalElements?: number;
  totalPages?: number;
  last?: boolean;
}

export interface Tokens {
  accessToken?: string;
  refreshToken?: string;
  expiresIn?: number;
  refreshExpiresIn?: number;
}

/** Where tokens live: SecureStore in the apps, memory in tests. */
export interface TokenStorage {
  get(): Promise<Tokens | null>;
  set(tokens: Tokens | null): Promise<void>;
}

export function memoryTokenStorage(initial: Tokens | null = null): TokenStorage {
  let value = initial;
  return {
    get: async () => value,
    set: async (t) => {
      value = t;
    },
  };
}

/** Appends defined, non-empty params as a query string. */
export function withQuery(path: string, params: Record<string, string | number | boolean | null | undefined>) {
  const qs = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== null && v !== '') qs.set(k, String(v));
  const s = qs.toString();
  return s ? `${path}?${s}` : path;
}

export interface RequestOptions {
  method?: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
  body?: unknown;
  /** false = no Authorization header and no refresh (login, refresh, public endpoints). */
  auth?: boolean;
  headers?: Record<string, string>;
}

export interface ApiClientConfig {
  /** Gateway base incl. `/api`, e.g. http://192.168.1.10:18080/api; paths start at `/v1`. */
  baseUrl: string;
  storage: TokenStorage;
  /** Accept-Language (vi / en / ko): the backend localizes `message`. */
  language?: () => string;
  /** IANA zone sent as X-Client-Timezone (login history). */
  timezone?: () => string | undefined;
  /**
   * How to trade a refresh token for new tokens. Default: ERP staff `POST /v1/auth/refresh-token`. The shop app passes
   * the customer realm's Keycloak token endpoint instead (customer tokens never go through the IAM auth API).
   */
  refresh?: (refreshToken: string) => Promise<Tokens>;
  /** Called once when the session is gone (refresh failed): the app clears caches and shows login. */
  onSessionExpired?: () => void;
  fetch?: typeof fetch;
}

export type ApiClient = ReturnType<typeof createApiClient>;

export function createApiClient(config: ApiClientConfig) {
  const doFetch = config.fetch ?? ((...args: Parameters<typeof fetch>) => fetch(...args));
  let refreshing: Promise<boolean> | null = null;

  /** POST /auth/refresh-token once for all concurrent 401s: the refresh token rotates (reuse = logout). */
  function refreshTokens(): Promise<boolean> {
    refreshing ??= (async () => {
      const current = await config.storage.get();
      if (!current?.refreshToken) return false;
      try {
        let next: Tokens | undefined;
        if (config.refresh) next = await config.refresh(current.refreshToken);
        else {
          const res = await doFetch(`${config.baseUrl}/v1/auth/refresh-token`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify({ refreshToken: current.refreshToken }),
          });
          const json = (await res.json().catch(() => null)) as ApiMessage<Tokens> | null;
          if (!res.ok) throw new Error('refresh failed');
          next = json?.data;
        }
        if (!next?.accessToken) throw new Error('refresh failed');
        await config.storage.set(next);
        return true;
      } catch {
        await config.storage.set(null);
        config.onSessionExpired?.();
        return false;
      }
    })().finally(() => {
      refreshing = null;
    });
    return refreshing;
  }

  async function request<T>(path: string, opts: RequestOptions = {}, retry = true): Promise<T> {
    const { method = 'GET', body, auth = true, headers: extra } = opts;
    const headers: Record<string, string> = { Accept: 'application/json', ...extra };
    const lang = config.language?.();
    if (lang) headers['Accept-Language'] = lang;
    const tz = config.timezone?.();
    if (tz) headers['X-Client-Timezone'] = tz;
    // multipart upload: fetch sets Content-Type with the boundary itself
    const multipart = typeof FormData !== 'undefined' && body instanceof FormData;
    if (body !== undefined && !multipart) headers['Content-Type'] = 'application/json';
    const token = auth ? (await config.storage.get())?.accessToken : undefined;
    if (token) headers.Authorization = `Bearer ${token}`;

    let res: Response;
    try {
      res = await doFetch(config.baseUrl + path, {
        method,
        headers,
        body: body === undefined ? undefined : multipart ? (body as FormData) : JSON.stringify(body),
      });
    } catch (e) {
      // Network down / host unreachable: status 0 so screens can show the offline message.
      throw new ApiError(0, 'NETWORK', e instanceof Error ? e.message : 'Network error');
    }

    if (res.status === 401 && token && retry && (await refreshTokens())) return request<T>(path, opts, false);

    const json = (await res.json().catch(() => null)) as ApiMessage<T> | null;
    if (!res.ok || json?.result === false)
      throw new ApiError(res.status, json?.code, json?.message ?? `HTTP ${res.status}`, json?.errors);
    return json?.data as T;
  }

  return { request, refreshTokens, storage: config.storage };
}
