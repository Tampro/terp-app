import { scrubBreadcrumb, scrubEvent, scrubText, scrubUrl, scrubValue } from '@/lib/scrub';

describe('scrubText', () => {
  it('masks e-mails, JWTs and bearer tokens', () => {
    const jwt = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.abc-def_123';
    expect(scrubText(`user zz@example.com token ${jwt}`)).toBe('user [email] token [jwt]');
    expect(scrubText('Authorization: Bearer abc.def-123')).toBe('Authorization: Bearer [redacted]');
  });
});

describe('scrubUrl', () => {
  it('drops query and fragment (reset links carry tokens)', () => {
    expect(scrubUrl('http://gw/api/v1/auth/reset-password?token=abc#x')).toBe('http://gw/api/v1/auth/reset-password');
    expect(scrubUrl('http://gw/api/v1/me')).toBe('http://gw/api/v1/me');
  });
});

describe('scrubValue', () => {
  it('redacts sensitive keys at any depth and scrubs strings', () => {
    expect(
      scrubValue({ a: { refreshToken: 'R', Password: 'p', note: 'mail zz@example.com' }, list: [{ authorization: 'x' }] }),
    ).toEqual({ a: { refreshToken: '[redacted]', Password: '[redacted]', note: 'mail [email]' }, list: [{ authorization: '[redacted]' }] });
  });
});

describe('scrubEvent', () => {
  it('removes the user and request details, keeps a bare URL, scrubs messages and breadcrumbs', () => {
    const e = scrubEvent({
      user: { id: '1', email: 'zz@example.com' },
      request: { url: 'http://gw/api/v1/x?q=1', headers: { Authorization: 'Bearer t' }, cookies: 'c', data: '{"password":"p"}' },
      message: 'failed for zz@example.com',
      exception: { values: [{ value: 'token eyJa.eyJb.c' }] },
      extra: { accessToken: 'A' },
      breadcrumbs: [
        { category: 'console', message: 'log user zz@example.com' },
        { category: 'fetch', data: { url: 'http://gw/api/v1/a?token=1', method: 'POST', request_body: '{}', status_code: 401 } },
      ],
    });
    expect(e.user).toBeUndefined();
    expect(e.request).toEqual({ url: 'http://gw/api/v1/x' });
    expect(e.message).toBe('failed for [email]');
    expect(e.exception?.values?.[0].value).toBe('token [jwt]');
    expect(e.extra).toEqual({ accessToken: '[redacted]' });
    expect(e.breadcrumbs).toEqual([{ category: 'fetch', data: { url: 'http://gw/api/v1/a', method: 'POST', status_code: 401 } }]);
  });
});

describe('scrubBreadcrumb', () => {
  it('drops console crumbs and strips navigation URLs', () => {
    expect(scrubBreadcrumb({ category: 'console', message: 'x' })).toBeNull();
    expect(scrubBreadcrumb({ category: 'navigation', data: { from: '/a?x=1', to: '/b#y' } })).toEqual({
      category: 'navigation',
      data: { from: '/a', to: '/b' },
    });
  });
});
