import { useNetInfo } from '@react-native-community/netinfo';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen } from '@testing-library/react-native';

import NotFound from '@/app/+not-found';
import { isOffline, OfflineBanner } from '@/components/offline-banner';

jest.mock('@react-native-community/netinfo', () => ({ useNetInfo: jest.fn() }));
jest.mock('react-native-safe-area-context', () => {
  const actual = jest.requireActual('react-native-safe-area-context');
  return { ...actual, useSafeAreaInsets: () => ({ top: 0, bottom: 0, left: 0, right: 0 }) };
});
jest.mock('expo-router', () => ({ router: { replace: jest.fn() }, Stack: { Screen: () => null } }));

const net = useNetInfo as jest.Mock;

beforeEach(() => {
  jest.clearAllMocks();
  languageStore.reset('vi');
});

describe('isOffline', () => {
  it('offline = no network, or network without internet once known; unknown is not offline', () => {
    expect(isOffline({ isConnected: false, isInternetReachable: null })).toBe(true);
    expect(isOffline({ isConnected: true, isInternetReachable: false })).toBe(true);
    expect(isOffline({ isConnected: true, isInternetReachable: null })).toBe(false);
    expect(isOffline({ isConnected: null, isInternetReachable: null })).toBe(false);
    expect(isOffline({ isConnected: true, isInternetReachable: true })).toBe(false);
  });
});

describe('OfflineBanner', () => {
  it('shows the message only while offline', async () => {
    net.mockReturnValue({ isConnected: true, isInternetReachable: true });
    const { rerender } = await render(<OfflineBanner />);
    expect(screen.queryByTestId('offline-banner')).toBeNull();

    net.mockReturnValue({ isConnected: false, isInternetReachable: false });
    await rerender(<OfflineBanner />);
    expect(screen.getByTestId('offline-banner')).toHaveTextContent('Không có kết nối. Kiểm tra mạng rồi thử lại.');
  });
});

describe('+not-found', () => {
  it('explains the unknown link and goes home', async () => {
    const { router } = jest.requireMock('expo-router');
    await render(<NotFound />);
    expect(screen.getByTestId('not-found')).toHaveTextContent(/Không tìm thấy trang/);
    await fireEvent.press(screen.getByTestId('not-found-home'));
    expect(router.replace).toHaveBeenCalledWith('/');
  });
});
