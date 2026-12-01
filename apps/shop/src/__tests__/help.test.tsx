import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Linking } from 'react-native';

import Help from '@/app/help/index';
import AuthCallback from '@/app/callback';
import HelpPage from '@/app/help/[page]';
import { ShopApi } from '@/services/shop.service';
import { openDays, SupportApi, telUrl } from '@/services/support.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({ router: { push: jest.fn() }, Stack: { Screen: () => null }, useLocalSearchParams: () => mockParams }));
const { router } = jest.requireMock('expo-router');

const portal = {
  slug: 'zz-help',
  brandName: 'ZZ Hỗ trợ',
  content: {
    supportInformation: { responseTime: 'Trong 24 giờ', openingHours: '09:00', closingHours: '18:00', businessHours: [{ day: 'MONDAY', open: true }, { day: 'SUNDAY', open: false }] },
    contactInformation: { phone: '1588-0000', email: 'zz@example.com' },
  },
  pages: [{ id: '1', title: 'ZZ Điều khoản', slug: 'terms', showInFooter: true }],
};

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  mockParams = {};
});

describe('helpers', () => {
  it('tel link keeps digits and +; open days in order', () => {
    expect(telUrl('1588-0000')).toBe('tel:15880000');
    expect(telUrl('+82 (2) 123')).toBe('tel:+822123');
    expect(telUrl('n/a')).toBeNull();
    expect(openDays(portal.content.supportInformation.businessHours)).toEqual(['MONDAY']);
  });
});

describe('Customer centre', () => {
  it('no portal (supportSlug null): only the 1:1 question', async () => {
    jest.spyOn(ShopApi, 'home').mockResolvedValue({ supportSlug: null });
    const p = jest.spyOn(SupportApi, 'portal');
    await render(<Help />);
    expect(await screen.findByTestId('help-no-portal')).toBeOnTheScreen();
    await fireEvent.press(screen.getByTestId('help-ask'));
    expect(router.push).toHaveBeenCalledWith('/inquiries');
    expect(p).not.toHaveBeenCalled();
  });

  it('contact, FAQ (answer as text on tap, search), pages', async () => {
    jest.spyOn(ShopApi, 'home').mockResolvedValue({ supportSlug: 'zz-help' });
    jest.spyOn(SupportApi, 'portal').mockResolvedValue(portal);
    const faqs = jest
      .spyOn(SupportApi, 'faqs')
      .mockResolvedValue({ content: [{ id: '13', title: 'Đổi mật khẩu?', description: 'Vào Hồ sơ &gt; Đổi mật khẩu.' }], last: true });
    const open = jest.spyOn(Linking, 'openURL').mockResolvedValue(undefined);
    await render(<Help />);
    expect(await screen.findByTestId('help-days')).toHaveTextContent('T2 · 09:00 – 18:00');
    await fireEvent.press(screen.getByTestId('help-call'));
    expect(open).toHaveBeenCalledWith('tel:15880000');
    expect(screen.queryByTestId('faq-13-answer')).toBeNull();
    await fireEvent.press(screen.getByTestId('faq-13'));
    expect(screen.getByTestId('faq-13-answer')).toHaveTextContent('Vào Hồ sơ > Đổi mật khẩu.');
    await fireEvent.changeText(screen.getByTestId('help-search'), ' mật khẩu ');
    await fireEvent(screen.getByTestId('help-search'), 'submitEditing');
    await waitFor(() => expect(faqs).toHaveBeenLastCalledWith('zz-help', 'mật khẩu', 0));
    await fireEvent.press(screen.getByTestId('help-page-terms'));
    expect(router.push).toHaveBeenCalledWith({ pathname: '/help/[page]', params: { page: 'terms', slug: 'zz-help', title: 'ZZ Điều khoản' } });
  });
});

describe('Portal page', () => {
  it('shows the page as text; removed page → error', async () => {
    mockParams = { slug: 'zz-help', page: 'terms' };
    jest.spyOn(SupportApi, 'page').mockResolvedValueOnce({ page: { title: 'ZZ Điều khoản' }, contents: '<p>Điều 1</p><p>Điều 2</p>' });
    await render(<HelpPage />);
    expect(await screen.findByText('Điều 1\nĐiều 2')).toBeOnTheScreen();

    jest.spyOn(SupportApi, 'page').mockRejectedValueOnce(new ApiError(404, 'SUP_026', 'Không tìm thấy trang.'));
    await render(<HelpPage />);
    expect(await screen.findByTestId('help-page-error')).toHaveTextContent(/Không tìm thấy trang\./);
  });
});

describe('Login redirect route', () => {
  it('goes back to where the login started (never "page not found")', async () => {
    router.canGoBack = jest.fn(() => true);
    router.back = jest.fn();
    await render(<AuthCallback />);
    expect(router.back).toHaveBeenCalled();
    router.canGoBack = jest.fn(() => false);
    router.replace = jest.fn();
    await render(<AuthCallback />);
    expect(router.replace).toHaveBeenCalledWith('/');
  });
});
