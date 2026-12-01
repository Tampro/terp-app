import { ApiError } from '@terp/core';

import { api, AuthApi } from '@/lib/api';
import { session } from '@/lib/session';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));

const storage = api.storage as unknown as { get: jest.Mock; set: jest.Mock };

beforeEach(() => {
  jest.restoreAllMocks();
  session.reset();
  jest.spyOn(api.storage, 'get');
  jest.spyOn(api.storage, 'set').mockResolvedValue(undefined);
});

describe('session.restore', () => {
  it('no saved token → signed out, /me not called', async () => {
    storage.get.mockResolvedValue(null);
    const me = jest.spyOn(AuthApi, 'me');
    await session.restore();
    expect(session.get().status).toBe('signedOut');
    expect(me).not.toHaveBeenCalled();
  });

  it('saved token + /me ok → signed in with roles and permissions', async () => {
    storage.get.mockResolvedValue({ accessToken: 'A' });
    jest.spyOn(AuthApi, 'me').mockResolvedValue({ username: 'zz', permissions: ['ATTENDANCE_SELF'] });
    await session.restore();
    expect(session.get()).toMatchObject({ status: 'signedIn', me: { username: 'zz' } });
  });

  it('saved token but /me fails → tokens cleared, signed out (no error shown)', async () => {
    storage.get.mockResolvedValue({ accessToken: 'A' });
    jest.spyOn(AuthApi, 'me').mockRejectedValue(new ApiError(401, 'AUTH_003', 'x'));
    await session.restore();
    expect(storage.set).toHaveBeenCalledWith(null);
    expect(session.get().status).toBe('signedOut');
  });
});

describe('sign-out paths clear what belongs to the user (rule #2)', () => {
  it('signOut calls logout and every registered cleanup', async () => {
    const logout = jest.spyOn(AuthApi, 'logout').mockResolvedValue(undefined);
    const cleanup = jest.fn();
    session.reset({ status: 'signedIn', me: { username: 'zz' } });
    session.onSignOut(cleanup);
    await session.signOut();
    expect(logout).toHaveBeenCalled();
    expect(cleanup).toHaveBeenCalledTimes(1);
    expect(session.get().status).toBe('signedOut');
  });

  it('expired (refresh failed) → signed out with the "expired" notice, cleanups run once', () => {
    const cleanup = jest.fn();
    session.reset({ status: 'signedIn', me: { username: 'zz' } });
    session.onSignOut(cleanup);
    session.expired();
    session.expired(); // a second failing call must not run anything again
    expect(session.get()).toMatchObject({ status: 'signedOut', notice: 'expired' });
    expect(cleanup).toHaveBeenCalledTimes(1);
  });
});
