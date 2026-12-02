import { ApiError, createApiClient, memoryTokenStorage, withQuery } from './api';
import { createAuthService, hasPermission } from './auth';

const BASE = 'http://gw/api';

function json(status: number, body: unknown) {
  return { ok: status >= 200 && status < 300, status, json: async () => body } as Response;
}

/** fetch mock routed by path; records every call. */
function mockFetch(handler: (path: string, init: RequestInit) => Response | Promise<Response>) {
  const calls: { path: string; init: RequestInit }[] = [];
  const fn = jest.fn(async (url: string | URL | Request, init?: RequestInit) => {
    const path = String(url).replace(BASE, '');
    calls.push({ path, init: init ?? {} });
    return handler(path, init ?? {});
  });
  return { fn: fn as unknown as typeof fetch, calls };
}

const header = (init: RequestInit, name: string) => (init.headers as Record<string, string>)[name];

describe('withQuery', () => {
  it('skips undefined, null and empty values', () => {
    expect(withQuery('/v1/x', { a: 1, b: undefined, c: null, d: '', e: false })).toBe('/v1/x?a=1&e=false');
    expect(withQuery('/v1/x', {})).toBe('/v1/x');
  });
});

describe('request', () => {
  it('unwraps data and sends auth, language and timezone headers', async () => {
    const f = mockFetch(() => json(200, { result: true, data: { id: 7 } }));
    const api = createApiClient({
      baseUrl: BASE,
      storage: memoryTokenStorage({ accessToken: 'A1' }),
      language: () => 'ko',
      timezone: () => 'Asia/Seoul',
      fetch: f.fn,
    });
    await expect(api.request<{ id: number }>('/v1/thing')).resolves.toEqual({ id: 7 });
    const init = f.calls[0].init;
    expect(header(init, 'Authorization')).toBe('Bearer A1');
    expect(header(init, 'Accept-Language')).toBe('ko');
    expect(header(init, 'X-Client-Timezone')).toBe('Asia/Seoul');
  });

  it('sends FormData as is (multipart: no JSON content type) and JSON otherwise', async () => {
    const f = mockFetch(() => json(200, { result: true, data: null }));
    const api = createApiClient({ baseUrl: BASE, storage: memoryTokenStorage({ accessToken: 'A1' }), fetch: f.fn });
    const form = new FormData();
    form.append('file', 'x');
    await api.request('/v1/upload', { method: 'POST', body: form });
    expect(f.calls[0].init.body).toBe(form);
    expect(header(f.calls[0].init, 'Content-Type')).toBeUndefined();
    await api.request('/v1/json', { method: 'POST', body: { a: 1 } });
    expect(f.calls[1].init.body).toBe('{"a":1}');
    expect(header(f.calls[1].init, 'Content-Type')).toBe('application/json');
  });

  it('throws ApiError with the backend code, message and field errors', async () => {
    const f = mockFetch(() =>
      json(400, { result: false, code: 'COMMON_001', message: 'Sai dữ liệu', errors: [{ field: 'name', message: 'x' }] }),
    );
    const api = createApiClient({ baseUrl: BASE, storage: memoryTokenStorage(), fetch: f.fn });
    const err = await api.request<never>('/v1/x', { method: 'POST', body: {} }).catch((e: unknown) => e as ApiError);
    expect(err).toBeInstanceOf(ApiError);
    expect(err).toMatchObject({ status: 400, code: 'COMMON_001', message: 'Sai dữ liệu' });
    expect(err.errors).toEqual([{ field: 'name', message: 'x' }]);
  });

  it('maps a network failure to status 0 / NETWORK', async () => {
    const fn = jest.fn(async () => {
      throw new TypeError('Network request failed');
    }) as unknown as typeof fetch;
    const api = createApiClient({ baseUrl: BASE, storage: memoryTokenStorage(), fetch: fn });
    await expect(api.request('/v1/x')).rejects.toMatchObject({ status: 0, code: 'NETWORK' });
  });

  it('does not send Authorization when auth is false', async () => {
    const f = mockFetch(() => json(200, { data: null }));
    const api = createApiClient({ baseUrl: BASE, storage: memoryTokenStorage({ accessToken: 'A1' }), fetch: f.fn });
    await api.request('/v1/public', { auth: false });
    expect(header(f.calls[0].init, 'Authorization')).toBeUndefined();
  });
});

describe('refresh on 401', () => {
  it('refreshes ONCE for parallel 401s, then retries each request with the new token', async () => {
    const storage = memoryTokenStorage({ accessToken: 'OLD', refreshToken: 'R1' });
    const f = mockFetch((path, init) => {
      if (path === '/v1/auth/refresh-token') return json(200, { data: { accessToken: 'NEW', refreshToken: 'R2' } });
      return header(init, 'Authorization') === 'Bearer NEW' ? json(200, { data: path }) : json(401, {});
    });
    const api = createApiClient({ baseUrl: BASE, storage, fetch: f.fn });

    const results = await Promise.all([api.request('/v1/a'), api.request('/v1/b'), api.request('/v1/c')]);

    expect(results).toEqual(['/v1/a', '/v1/b', '/v1/c']);
    expect(f.calls.filter((c) => c.path === '/v1/auth/refresh-token')).toHaveLength(1);
    expect(JSON.parse(String(f.calls.find((c) => c.path === '/v1/auth/refresh-token')!.init.body))).toEqual({
      refreshToken: 'R1',
    });
    await expect(storage.get()).resolves.toMatchObject({ accessToken: 'NEW', refreshToken: 'R2' });
  });

  it('clears tokens and reports the expired session when refresh fails', async () => {
    const storage = memoryTokenStorage({ accessToken: 'OLD', refreshToken: 'R1' });
    const onSessionExpired = jest.fn();
    const f = mockFetch((path) =>
      path === '/v1/auth/refresh-token' ? json(401, { code: 'AUTH_010' }) : json(401, { code: 'COMMON_003', message: 'x' }),
    );
    const api = createApiClient({ baseUrl: BASE, storage, fetch: f.fn, onSessionExpired });

    await expect(api.request('/v1/a')).rejects.toMatchObject({ status: 401 });
    await expect(storage.get()).resolves.toBeNull();
    expect(onSessionExpired).toHaveBeenCalledTimes(1);
  });

  it('retries only once: a second 401 after refresh is returned as an error', async () => {
    const f = mockFetch((path) =>
      path === '/v1/auth/refresh-token' ? json(200, { data: { accessToken: 'NEW', refreshToken: 'R2' } }) : json(401, {}),
    );
    const api = createApiClient({
      baseUrl: BASE,
      storage: memoryTokenStorage({ accessToken: 'OLD', refreshToken: 'R1' }),
      fetch: f.fn,
    });
    await expect(api.request('/v1/a')).rejects.toMatchObject({ status: 401 });
    expect(f.calls.map((c) => c.path)).toEqual(['/v1/a', '/v1/auth/refresh-token', '/v1/a']);
  });
});

describe('custom refresh (shop: customer realm token endpoint)', () => {
  it('uses config.refresh instead of /v1/auth/refresh-token and stores the new pair', async () => {
    const storage = memoryTokenStorage({ accessToken: 'OLD', refreshToken: 'R1' });
    const refresh = jest.fn(async () => ({ accessToken: 'NEW', refreshToken: 'R2' }));
    const f = mockFetch((path, init) => (header(init, 'Authorization') === 'Bearer NEW' ? json(200, { data: 'ok' }) : json(401, {})));
    const api = createApiClient({ baseUrl: BASE, storage, fetch: f.fn, refresh });
    await expect(api.request('/v1/x')).resolves.toBe('ok');
    expect(refresh).toHaveBeenCalledWith('R1');
    expect(f.calls.some((c) => c.path.includes('refresh-token'))).toBe(false);
    await expect(storage.get()).resolves.toMatchObject({ refreshToken: 'R2' });
  });
});

describe('auth service', () => {
  it('stores tokens on login and clears them on logout even if the call fails', async () => {
    const storage = memoryTokenStorage();
    const f = mockFetch((path) =>
      path === '/v1/auth/login' ? json(200, { data: { accessToken: 'A', refreshToken: 'R' } }) : json(500, {}),
    );
    const auth = createAuthService(createApiClient({ baseUrl: BASE, storage, fetch: f.fn }));
    await auth.login('zz_user', 'pw');
    await expect(storage.get()).resolves.toMatchObject({ accessToken: 'A' });
    await auth.logout();
    await expect(storage.get()).resolves.toBeNull();
  });

  it('hasPermission: super admin or any listed code', () => {
    expect(hasPermission(null, 'X')).toBe(false);
    expect(hasPermission({ permissions: ['A', 'B'] }, 'C', 'B')).toBe(true);
    expect(hasPermission({ superAdmin: true }, 'X')).toBe(true);
  });
});
