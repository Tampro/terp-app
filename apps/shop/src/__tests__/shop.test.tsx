import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import * as Location from 'expo-location';

import Search from '@/app/(tabs)/search';
import ItemDetail from '@/app/item/[id]';
import Join from '@/app/join';
import ChooseStore from '@/app/store';
import { api, fromKeycloak } from '@/lib/api';
import { customer } from '@/lib/customer';
import { htmlToText } from '@/lib/html';
import { formatWon } from '@/lib/money';
import { storeSelect } from '@/lib/store-select';
import { MemberApi, ShopApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-location', () => ({
  requestForegroundPermissionsAsync: jest.fn(),
  getCurrentPositionAsync: jest.fn(),
  getLastKnownPositionAsync: jest.fn(),
  Accuracy: { Balanced: 3, High: 4 },
}));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({
  router: { push: jest.fn(), back: jest.fn() },
  Stack: { Screen: () => null },
  useLocalSearchParams: () => mockParams,
}));

const page = <T,>(content: T[], last = true) => ({ content, last });

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  storeSelect.reset(null);
  customer.reset({ status: 'guest', member: null });
  mockParams = {};
});

describe('helpers', () => {
  it('won amounts: number or string, no decimals', () => {
    expect(formatWon(12000)).toBe('₩12,000');
    expect(formatWon('3500.00')).toBe('₩3,500');
    expect(formatWon(null)).toBe('-');
  });
  it('item description HTML → plain text (never rendered)', () => {
    expect(htmlToText('<p>Sữa <b>tươi</b></p><p>1&nbsp;L &amp; ít đường</p><script>x()</script>')).toBe('Sữa tươi\n1 L & ít đường');
  });
  it('Keycloak token answer → token pair', () => {
    expect(fromKeycloak({ access_token: 'A', refresh_token: 'R', expires_in: 300 })).toEqual({
      accessToken: 'A',
      refreshToken: 'R',
      expiresIn: 300,
      refreshExpiresIn: undefined,
    });
  });
});

describe('customer session', () => {
  it('no token → guest; token + MEM_004 → needs join; join → member', async () => {
    customer.reset();
    jest.spyOn(api.storage, 'get').mockResolvedValueOnce(null);
    await customer.restore();
    expect(customer.get().status).toBe('guest');

    jest.spyOn(api.storage, 'get').mockResolvedValue({ accessToken: 'A' });
    jest.spyOn(MemberApi, 'get').mockRejectedValue(new ApiError(404, 'MEM_004', 'x'));
    await customer.restore();
    expect(customer.get().status).toBe('needsJoin');

    const join = jest.spyOn(MemberApi, 'join').mockResolvedValue({ customerId: 'c1', status: 'ACTIVE' });
    await customer.join(false);
    expect(join).toHaveBeenCalledWith(false);
    expect(customer.get()).toMatchObject({ status: 'member', member: { customerId: 'c1' } });
  });
});

describe('Join', () => {
  it('needs both required consents; marketing is optional', async () => {
    const join = jest.spyOn(customer, 'join').mockResolvedValue(undefined);
    await render(<Join />);
    expect(screen.getByTestId('join-submit')).toBeDisabled();
    await fireEvent.press(screen.getByTestId('join-terms'));
    expect(screen.getByTestId('join-submit')).toBeDisabled();
    await fireEvent.press(screen.getByTestId('join-privacy'));
    await fireEvent.press(screen.getByTestId('join-submit'));
    await waitFor(() => expect(join).toHaveBeenCalledWith(false));
  });
});

describe('Choose store', () => {
  it('location granted → resolve → store saved', async () => {
    (Location.requestForegroundPermissionsAsync as jest.Mock).mockResolvedValue({ status: 'granted' });
    (Location.getCurrentPositionAsync as jest.Mock).mockResolvedValue({ coords: { latitude: 37.5, longitude: 127.0 } });
    const resolve = jest.spyOn(ShopApi, 'resolve').mockResolvedValue({ store: { id: 's9', name: 'ZZ 강남점' }, orderableNow: true });
    await render(<ChooseStore />);
    await fireEvent.press(screen.getByTestId('store-use-location'));
    await waitFor(() => expect(storeSelect.get()).toMatchObject({ id: 's9', name: 'ZZ 강남점', source: 'location' }));
    expect(resolve).toHaveBeenCalledWith(37.5, 127.0);
  });

  it('permission refused → explanation, nothing resolved', async () => {
    (Location.requestForegroundPermissionsAsync as jest.Mock).mockResolvedValue({ status: 'denied' });
    const resolve = jest.spyOn(ShopApi, 'resolve');
    await render(<ChooseStore />);
    await fireEvent.press(screen.getByTestId('store-use-location'));
    expect(await screen.findByTestId('store-error')).toHaveTextContent(/từ chối quyền vị trí/);
    expect(resolve).not.toHaveBeenCalled();
  });

  it('no position at all (current and last known fail) → clear location message, nothing resolved', async () => {
    (Location.requestForegroundPermissionsAsync as jest.Mock).mockResolvedValue({ status: 'granted' });
    (Location.getCurrentPositionAsync as jest.Mock).mockRejectedValue(new Error('unsatisfied device settings'));
    (Location.getLastKnownPositionAsync as jest.Mock).mockResolvedValue(null);
    const resolve = jest.spyOn(ShopApi, 'resolve');
    await render(<ChooseStore />);
    await fireEvent.press(screen.getByTestId('store-use-location'));
    expect(await screen.findByTestId('store-error')).toHaveTextContent(/Không lấy được vị trí/);
    expect(resolve).not.toHaveBeenCalled();
  });

  it('STO_010 (no store delivers here)', async () => {
    (Location.requestForegroundPermissionsAsync as jest.Mock).mockResolvedValue({ status: 'granted' });
    (Location.getCurrentPositionAsync as jest.Mock).mockResolvedValue({ coords: { latitude: 1, longitude: 2 } });
    jest.spyOn(ShopApi, 'resolve').mockRejectedValue(new ApiError(404, 'STO_010', 'x'));
    await render(<ChooseStore />);
    await fireEvent.press(screen.getByTestId('store-use-location'));
    expect(await screen.findByTestId('store-error')).toHaveTextContent('Chưa có cửa hàng giao tới đây');
  });
});

describe('Search', () => {
  it('searches at the selected store on submit and shows the corrected query', async () => {
    storeSelect.reset({ id: 's9', name: 'ZZ', source: 'location' });
    jest.spyOn(ShopApi, 'popularKeywords').mockResolvedValue({ keywords: [] });
    const search = jest.spyOn(ShopApi, 'search').mockResolvedValue({
      query: 'milkk',
      effectiveQuery: 'milk',
      items: page([{ itemId: 'i1', name: 'ZZ Milk', salePrice: 2500 }]),
    });
    await render(<Search />);
    await fireEvent.changeText(await screen.findByTestId('search-input'), ' milkk ');
    await fireEvent(screen.getByTestId('search-input'), 'submitEditing');
    expect(await screen.findByTestId('item-i1-price')).toHaveTextContent('₩2,500');
    expect(search).toHaveBeenCalledWith('s9', 'milkk', 0);
    expect(screen.getByTestId('search-corrected')).toHaveTextContent(/"milk"/);
  });
});

describe('Item detail', () => {
  it('STO_017 → not sold at this store', async () => {
    storeSelect.reset({ id: 's9', source: 'location' });
    mockParams = { id: 'i1' };
    jest.spyOn(ShopApi, 'item').mockRejectedValue(new ApiError(404, 'STO_017', 'x'));
    await render(<ItemDetail />);
    expect(await screen.findByTestId('item-not-here')).toBeOnTheScreen();
  });

  it('price of the selected store and sold-out flag', async () => {
    storeSelect.reset({ id: 's9', source: 'location' });
    mockParams = { id: 'i1' };
    jest.spyOn(ShopApi, 'item').mockResolvedValue({ item: { itemId: 'i1', name: 'ZZ Milk', salePrice: '2500', soldOut: true }, imageUrls: [] });
    await render(<ItemDetail />);
    expect(await screen.findByTestId('item-price')).toHaveTextContent('₩2,500');
    expect(screen.getByTestId('item-sold-out')).toBeOnTheScreen();
  });
});
