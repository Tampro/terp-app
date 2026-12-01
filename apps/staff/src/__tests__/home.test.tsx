import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import { languageStore } from '@terp/i18n';

import Home from '@/app/index';

// The screen talks to the backend only through '@/lib/api': mock that module.
// The factory runs before this file's consts are initialized, so the mocks are created inside it.
jest.mock('@/lib/api', () => {
  const { ApiError } = jest.requireActual('@terp/core');
  return {
    api: { storage: { get: jest.fn(), set: jest.fn() } },
    AuthApi: { login: jest.fn(), me: jest.fn(), logout: jest.fn() },
    ApiError,
  };
});
jest.mock('expo-router', () => {
  const { Text } = jest.requireActual('react-native');
  // expo-router's Link renders a Text: keep that, without a navigation container.
  return { Link: ({ children, testID }: { children: React.ReactNode; testID?: string }) => <Text testID={testID}>{children}</Text> };
});

const mocked = jest.requireMock('@/lib/api');
const mockStorage: { get: jest.Mock; set: jest.Mock } = mocked.api.storage;
const mockAuth: { login: jest.Mock; me: jest.Mock; logout: jest.Mock } = mocked.AuthApi;

beforeEach(() => {
  jest.clearAllMocks();
  languageStore.reset('vi'); // texts below are the Vietnamese ones; the default would follow the test machine's locale
});

describe('Home / login', () => {
  it('shows the login form when no token is stored; submit is disabled until both fields are filled', async () => {
    mockStorage.get.mockResolvedValue(null);
    await render(<Home />);
    const submit = await screen.findByTestId('login-submit');
    expect(submit).toBeDisabled();
    await fireEvent.changeText(screen.getByTestId('login-username'), 'zz_user');
    await fireEvent.changeText(screen.getByTestId('login-password'), 'pw');
    expect(screen.getByTestId('login-submit')).toBeEnabled();
    expect(mockAuth.me).not.toHaveBeenCalled();
  });

  it('logs in (trimmed username) and shows the user', async () => {
    mockStorage.get.mockResolvedValue(null);
    mockAuth.login.mockResolvedValue({});
    mockAuth.me.mockResolvedValue({ fullName: 'ZZ Tester', roles: ['EMPLOYEE'], permissions: ['A', 'B'] });
    await render(<Home />);
    await fireEvent.changeText(await screen.findByTestId('login-username'), '  zz_user ');
    await fireEvent.changeText(screen.getByTestId('login-password'), 'pw');
    await fireEvent.press(screen.getByTestId('login-submit'));
    expect(await screen.findByTestId('home-name')).toHaveTextContent('ZZ Tester');
    expect(mockAuth.login).toHaveBeenCalledWith('zz_user', 'pw');
    expect(screen.getByText('Số quyền: 2')).toBeOnTheScreen();
  });

  it('switches the language: labels change at once', async () => {
    mockStorage.get.mockResolvedValue(null);
    await render(<Home />);
    expect(await screen.findByText('Tên đăng nhập')).toBeOnTheScreen();
    await fireEvent.press(screen.getByTestId('lang-ko'));
    expect(screen.getByText('아이디')).toBeOnTheScreen();
    await fireEvent.press(screen.getByTestId('lang-en'));
    expect(screen.getByText('Username')).toBeOnTheScreen();
  });

  it('shows the backend code and message when login fails', async () => {
    const { ApiError } = jest.requireActual('@terp/core');
    mockStorage.get.mockResolvedValue(null);
    mockAuth.login.mockRejectedValue(new ApiError(400, 'AUTH_001', 'Tên đăng nhập hoặc mật khẩu không đúng.'));
    await render(<Home />);
    await fireEvent.changeText(await screen.findByTestId('login-username'), 'zz_user');
    await fireEvent.changeText(screen.getByTestId('login-password'), 'bad');
    await fireEvent.press(screen.getByTestId('login-submit'));
    expect(await screen.findByTestId('login-error')).toHaveTextContent(
      'AUTH_001: Tên đăng nhập hoặc mật khẩu không đúng.',
    );
  });

  it('restores the session from stored tokens, and logout returns to the form', async () => {
    mockStorage.get.mockResolvedValue({ accessToken: 'A' });
    mockAuth.me.mockResolvedValue({ username: 'zz_user' });
    mockAuth.logout.mockResolvedValue(undefined);
    await render(<Home />);
    expect(await screen.findByTestId('home-name')).toHaveTextContent('zz_user');
    await fireEvent.press(screen.getByTestId('home-logout'));
    await waitFor(() => expect(screen.getByTestId('login-submit')).toBeOnTheScreen());
    expect(mockAuth.logout).toHaveBeenCalledTimes(1);
  });

  it('falls back to the login form when stored tokens are no longer valid', async () => {
    mockStorage.get.mockResolvedValue({ accessToken: 'A' });
    mockAuth.me.mockRejectedValue(new Error('401'));
    await render(<Home />);
    expect(await screen.findByTestId('login-submit')).toBeOnTheScreen();
  });
});
