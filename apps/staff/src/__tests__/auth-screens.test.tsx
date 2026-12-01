import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import ForgotPassword from '@/app/(auth)/forgot-password';
import InitialPassword from '@/app/(auth)/initial-password';
import Login from '@/app/(auth)/login';
import { AuthApi } from '@/lib/api';
import { pendingLogin } from '@/lib/pending-login';
import { session } from '@/lib/session';
import { AuthFlowApi } from '@/services/staff.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-router', () => {
  const { Text } = jest.requireActual('react-native');
  return {
    router: { push: jest.fn(), back: jest.fn(), replace: jest.fn() },
    Link: ({ children, testID }: { children: React.ReactNode; testID?: string }) => <Text testID={testID}>{children}</Text>,
    Redirect: ({ href }: { href: string }) => <Text testID="redirect">{href}</Text>,
    Stack: { Screen: () => null },
  };
});

const { router } = jest.requireMock('expo-router');

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  session.reset({ status: 'signedOut', me: null });
  pendingLogin.clear();
});

async function fill(id: string, text: string) {
  await fireEvent.changeText(screen.getByTestId(id), text);
}

describe('Login', () => {
  it('shows required errors and calls nothing on an empty form', async () => {
    const login = jest.spyOn(AuthApi, 'login');
    await render(<Login />);
    await fireEvent.press(screen.getByTestId('login-submit'));
    expect(await screen.findByTestId('login-username-error')).toBeOnTheScreen();
    expect(screen.getByTestId('login-password-error')).toBeOnTheScreen();
    expect(login).not.toHaveBeenCalled();
  });

  it('logs in with the trimmed username and switches the session to signed in', async () => {
    const login = jest.spyOn(AuthApi, 'login').mockResolvedValue({});
    const signedIn = jest.spyOn(session, 'signedIn').mockResolvedValue(undefined);
    await render(<Login />);
    await fill('login-username', '  zz_user ');
    await fill('login-password', 'pw');
    await fireEvent.press(screen.getByTestId('login-submit'));
    await waitFor(() => expect(signedIn).toHaveBeenCalled());
    expect(login).toHaveBeenCalledWith('zz_user', 'pw');
  });

  it('AUTH_004 (temporary password) → keeps the credentials in memory and opens the new-password screen', async () => {
    jest.spyOn(AuthApi, 'login').mockRejectedValue(new ApiError(400, 'AUTH_004', 'must change'));
    await render(<Login />);
    await fill('login-username', 'zz_user');
    await fill('login-password', 'Temp#123');
    await fireEvent.press(screen.getByTestId('login-submit'));
    await waitFor(() => expect(router.push).toHaveBeenCalledWith('/initial-password'));
    expect(pendingLogin.get()).toEqual({ username: 'zz_user', password: 'Temp#123' });
    expect(screen.queryByTestId('login-error')).toBeNull();
  });

  it('shows the backend message for other errors', async () => {
    jest.spyOn(AuthApi, 'login').mockRejectedValue(new ApiError(401, 'AUTH_001', 'Sai tên đăng nhập hoặc mật khẩu.'));
    await render(<Login />);
    await fill('login-username', 'zz_user');
    await fill('login-password', 'bad');
    await fireEvent.press(screen.getByTestId('login-submit'));
    expect(await screen.findByTestId('login-error')).toHaveTextContent('Sai tên đăng nhập hoặc mật khẩu.');
  });

  it('tells the user when the session expired', async () => {
    session.reset({ status: 'signedOut', me: null, notice: 'expired' });
    await render(<Login />);
    expect(screen.getByTestId('login-expired')).toHaveTextContent(/hết hạn/);
  });
});

describe('InitialPassword', () => {
  it('without a pending login → back to /login', async () => {
    await render(<InitialPassword />);
    expect(screen.getByTestId('redirect')).toHaveTextContent('/login');
  });

  it('checks length and confirmation, then sends the temporary + new password and signs in', async () => {
    pendingLogin.set('zz_user', 'Temp#123');
    const call = jest.spyOn(AuthFlowApi, 'initialPassword').mockResolvedValue({});
    const signedIn = jest.spyOn(session, 'signedIn').mockResolvedValue(undefined);
    await render(<InitialPassword />);
    await fill('initial-new', 'short');
    await fill('initial-confirm', 'other');
    await fireEvent.press(screen.getByTestId('initial-submit'));
    expect(await screen.findByTestId('initial-new-error')).toBeOnTheScreen();
    expect(call).not.toHaveBeenCalled();

    await fill('initial-new', 'NewPass#2026');
    await fill('initial-confirm', 'NewPass#2026');
    await fireEvent.press(screen.getByTestId('initial-submit'));
    await waitFor(() => expect(signedIn).toHaveBeenCalled());
    expect(call).toHaveBeenCalledWith('zz_user', 'Temp#123', 'NewPass#2026');
    expect(pendingLogin.get()).toBeNull();
  });

  it('shows the policy error (AUTH_007) and keeps the screen', async () => {
    pendingLogin.set('zz_user', 'Temp#123');
    jest.spyOn(AuthFlowApi, 'initialPassword').mockRejectedValue(new ApiError(400, 'AUTH_007', 'Mật khẩu chưa đạt chính sách.'));
    await render(<InitialPassword />);
    await fill('initial-new', 'NewPass#2026');
    await fill('initial-confirm', 'NewPass#2026');
    await fireEvent.press(screen.getByTestId('initial-submit'));
    expect(await screen.findByTestId('initial-error')).toHaveTextContent('Mật khẩu chưa đạt chính sách.');
  });
});

describe('ForgotPassword', () => {
  it('validates the e-mail, then always says "sent" (no account enumeration)', async () => {
    const call = jest.spyOn(AuthFlowApi, 'forgotPassword').mockResolvedValue(null);
    await render(<ForgotPassword />);
    await fill('forgot-email', 'not-an-email');
    await fireEvent.press(screen.getByTestId('forgot-submit'));
    expect(await screen.findByTestId('forgot-email-error')).toBeOnTheScreen();
    expect(call).not.toHaveBeenCalled();

    await fill('forgot-email', ' zz@example.com ');
    await fireEvent.press(screen.getByTestId('forgot-submit'));
    expect(await screen.findByTestId('forgot-sent')).toHaveTextContent(/zz@example\.com/);
    expect(call).toHaveBeenCalledWith('zz@example.com');
  });
});
