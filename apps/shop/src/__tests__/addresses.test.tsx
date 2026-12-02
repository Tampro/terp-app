import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import * as Location from 'expo-location';

import AddressForm from '@/app/addresses/form';
import Addresses from '@/app/addresses/index';
import { addressProblems, draftOf, EMPTY_ADDRESS, toInput } from '@/lib/address-form';
import { customer } from '@/lib/customer';
import { AddressApi, MemberApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-location', () => ({
  requestForegroundPermissionsAsync: jest.fn(),
  getCurrentPositionAsync: jest.fn(),
  getLastKnownPositionAsync: jest.fn(),
  Accuracy: { High: 4 },
}));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({
  router: { push: jest.fn(), back: jest.fn() },
  Stack: { Screen: () => null },
  useLocalSearchParams: () => mockParams,
  useFocusEffect: () => undefined,
}));
const { router } = jest.requireMock('expo-router');
const loc = Location as jest.Mocked<typeof Location>;

const full = {
  ...EMPTY_ADDRESS,
  label: 'ZZ Nhà',
  recipientName: 'ZZ Khách',
  phone: '010-1234-5678',
  postcode: '08502',
  address1: 'ZZ 106 Gasan-ro',
  lat: 37.4752,
  lon: 126.894,
};

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
  mockParams = {};
});

describe('address form rules (backend limits)', () => {
  it('complete form has no problem; input is trimmed and empty extras dropped', () => {
    expect(addressProblems(full)).toEqual({});
    expect(toInput({ ...full, label: ' ZZ Nhà ', address2: '  ' })).toEqual({
      label: 'ZZ Nhà',
      recipientName: 'ZZ Khách',
      phone: '010-1234-5678',
      postcode: '08502',
      address1: 'ZZ 106 Gasan-ro',
      address2: undefined,
      deliveryNote: undefined,
      lat: 37.4752,
      lon: 126.894,
      isDefault: false,
    });
  });

  it('phone 9–11 digits ignoring - and spaces, postcode 5 digits, position required, lengths', () => {
    expect(addressProblems({ ...full, phone: '010-12' }).phone).toBe('addr.badPhone');
    expect(addressProblems({ ...full, phone: '02 123 4567' }).phone).toBeUndefined();
    expect(addressProblems({ ...full, postcode: '0850' }).postcode).toBe('addr.badPostcode');
    expect(addressProblems({ ...full, lat: undefined }).position).toBe('addr.noPosition');
    expect(addressProblems({ ...full, label: 'x'.repeat(31) }).label).toBe('addr.tooLong');
    expect(addressProblems(EMPTY_ADDRESS)).toMatchObject({ label: 'common.required', phone: 'common.required', postcode: 'common.required' });
  });

  it('draftOf reads string coordinates from the backend', () => {
    expect(draftOf({ label: 'A', lat: '37.5', lon: '127.0' })).toMatchObject({ lat: 37.5, lon: 127 });
    expect(draftOf({ label: 'A' }).lat).toBeUndefined();
  });
});

describe('Address form screen', () => {
  it('fills the position from the phone, then adds the address and goes back', async () => {
    loc.requestForegroundPermissionsAsync.mockResolvedValue({ status: 'granted' } as never);
    loc.getCurrentPositionAsync.mockResolvedValue({ coords: { latitude: 37.4752, longitude: 126.894 } } as never);
    const add = jest.spyOn(AddressApi, 'add').mockResolvedValue({ id: 'a1' });
    await render(<AddressForm />);
    await fireEvent.changeText(await screen.findByTestId('addr-label'), 'ZZ Nhà');
    await fireEvent.changeText(screen.getByTestId('addr-recipient'), 'ZZ Khách');
    await fireEvent.changeText(screen.getByTestId('addr-phone'), '010-1234-5678');
    await fireEvent.changeText(screen.getByTestId('addr-postcode'), '08502');
    await fireEvent.changeText(screen.getByTestId('addr-address1'), 'ZZ 106 Gasan-ro');
    await fireEvent.press(screen.getByTestId('addr-save'));
    expect(await screen.findByTestId('addr-position-error')).toBeOnTheScreen();
    expect(add).not.toHaveBeenCalled();
    await fireEvent.press(screen.getByTestId('addr-locate'));
    await waitFor(() => expect(screen.getByTestId('addr-position')).toHaveTextContent('37.47520, 126.89400'));
    await fireEvent.press(screen.getByTestId('addr-save'));
    await waitFor(() => expect(add).toHaveBeenCalledWith(expect.objectContaining({ label: 'ZZ Nhà', postcode: '08502', lat: 37.4752, lon: 126.894 })));
    expect(router.back).toHaveBeenCalled();
  });

  it('location refused → message, nothing saved', async () => {
    loc.requestForegroundPermissionsAsync.mockResolvedValue({ status: 'denied' } as never);
    await render(<AddressForm />);
    await fireEvent.press(await screen.findByTestId('addr-locate'));
    expect(await screen.findByTestId('addr-error')).toBeOnTheScreen();
  });

  it('edit: loads the address and PUTs it; backend refusal shown', async () => {
    mockParams = { id: 'a1' };
    jest.spyOn(MemberApi, 'addresses').mockResolvedValue([{ id: 'a1', ...full, isDefault: true }]);
    const update = jest.spyOn(AddressApi, 'update').mockRejectedValue(new ApiError(404, 'MEM_007', 'Không tìm thấy địa chỉ.'));
    await render(<AddressForm />);
    expect(await screen.findByTestId('addr-label')).toHaveDisplayValue('ZZ Nhà');
    expect(screen.queryByTestId('addr-default')).toBeNull(); // already the default
    await fireEvent.press(screen.getByTestId('addr-save'));
    await waitFor(() => expect(update).toHaveBeenCalledWith('a1', expect.objectContaining({ isDefault: true })));
    expect(await screen.findByTestId('addr-error')).toHaveTextContent('Không tìm thấy địa chỉ.');
  });
});

describe('Address list', () => {
  it('default badge, serving store, make default, add hidden at 10', async () => {
    const rows = [
      { id: 'a1', label: 'ZZ Nhà', isDefault: true, servingStore: { name: 'ZZ Store' } },
      { id: 'a2', label: 'ZZ Công ty', isDefault: false, servingStore: null },
    ];
    jest.spyOn(MemberApi, 'addresses').mockResolvedValue(rows);
    const mk = jest.spyOn(AddressApi, 'makeDefault').mockResolvedValue({});
    await render(<Addresses />);
    expect(await screen.findByTestId('address-a1-default')).toBeOnTheScreen();
    expect(screen.getByTestId('address-a1')).toHaveTextContent(/Giao bởi ZZ Store/);
    expect(screen.getByTestId('address-a2')).toHaveTextContent(/Chưa có cửa hàng giao tới/);
    expect(screen.queryByTestId('address-a1-make-default')).toBeNull();
    await fireEvent.press(screen.getByTestId('address-a2-make-default'));
    await waitFor(() => expect(mk).toHaveBeenCalledWith('a2'));
    expect(screen.getByTestId('addresses-add')).toBeOnTheScreen();
  });

  it('10 addresses: no add button, a note instead', async () => {
    jest.spyOn(MemberApi, 'addresses').mockResolvedValue(Array.from({ length: 10 }, (_, i) => ({ id: `a${i}`, label: `ZZ ${i}` })));
    await render(<Addresses />);
    expect(await screen.findByTestId('addresses-full')).toBeOnTheScreen();
    expect(screen.queryByTestId('addresses-add')).toBeNull();
  });
});
