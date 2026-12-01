import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Alert } from 'react-native';

import { AddToCart } from '@/components/add-to-cart';
import { ItemCard } from '@/components/item-card';
import { isAgeBlocked } from '@/lib/age-verify';
import { customer } from '@/lib/customer';
import { CartApi } from '@/services/order.service';
import { MemberApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-router', () => ({ router: { push: jest.fn() }, Stack: { Screen: () => null }, useLocalSearchParams: () => ({}) }));

type Btn = { text?: string; onPress?: () => unknown };
const blocked = () => new ApiError(400, 'ORD_029', 'Sản phẩm cần xác minh tuổi (19+): ZZ Soju.');

beforeEach(() => {
  jest.restoreAllMocks();
  languageStore.reset('vi');
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
  jest.spyOn(CartApi, 'plusOne').mockResolvedValue([]);
});

/** Presses the alert button with this label (the last Alert.alert call). */
async function pressAlert(alert: jest.SpyInstance, label: string) {
  const buttons = (alert.mock.calls.at(-1)?.[2] ?? []) as Btn[];
  await buttons.find((b) => b.text === label)?.onPress?.();
}

describe('19+ age verification', () => {
  it('only ORD_029 counts as an age block', () => {
    expect(isAgeBlocked(blocked())).toBe(true);
    expect(isAgeBlocked(new ApiError(400, 'ORD_001', 'x'))).toBe(false);
    expect(isAgeBlocked(null)).toBe(false);
  });

  it('cart add refused (ORD_029) → verify → add again', async () => {
    const setQty = jest.spyOn(CartApi, 'setQty').mockRejectedValueOnce(blocked()).mockResolvedValueOnce({});
    const verify = jest.spyOn(MemberApi, 'verifyAge').mockResolvedValue({ ageVerified: true });
    const alert = jest.spyOn(Alert, 'alert').mockImplementation(() => {});
    await render(<AddToCart storeId="7" item={{ itemId: '11', name: 'ZZ Soju', is19Plus: true }} />);
    await fireEvent.press(screen.getByTestId('item-add'));
    await waitFor(() => expect(alert).toHaveBeenCalledWith('Xác minh tuổi', 'Sản phẩm cần xác minh tuổi (19+): ZZ Soju.', expect.any(Array)));
    await pressAlert(alert, 'Xác minh tuổi');
    expect(verify).toHaveBeenCalled();
    await waitFor(() => expect(setQty).toHaveBeenCalledTimes(2));
    expect(await screen.findByTestId('item-add-msg')).toHaveTextContent('Đã thêm vào giỏ');
  });

  it('verification refused (MEM_009, stub off) → the backend message, no retry', async () => {
    const setQty = jest.spyOn(CartApi, 'setQty').mockRejectedValue(blocked());
    jest.spyOn(MemberApi, 'verifyAge').mockRejectedValue(new ApiError(400, 'MEM_009', 'Chưa hỗ trợ xác minh tuổi.'));
    const alert = jest.spyOn(Alert, 'alert').mockImplementation(() => {});
    await render(<AddToCart storeId="7" item={{ itemId: '11', is19Plus: true }} />);
    await fireEvent.press(screen.getByTestId('item-add'));
    await waitFor(() => expect(alert).toHaveBeenCalled());
    await pressAlert(alert, 'Xác minh tuổi');
    expect(alert).toHaveBeenLastCalledWith('Xác minh tuổi', 'Chưa hỗ trợ xác minh tuổi.');
    expect(setQty).toHaveBeenCalledTimes(1);
  });

  it('item card shows the 19+ badge', async () => {
    await render(<ItemCard item={{ itemId: '11', name: 'ZZ Soju', salePrice: 5000, is19Plus: true }} width={160} />);
    expect(screen.getByTestId('item-11-19')).toHaveTextContent('19+');
  });
});
