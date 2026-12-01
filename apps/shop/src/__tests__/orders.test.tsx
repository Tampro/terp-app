import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Alert } from 'react-native';

import CartTab from '@/app/(tabs)/cart';
import Checkout from '@/app/checkout';
import OrderDetail from '@/app/orders/[orderNo]';
import { AddToCart } from '@/components/add-to-cart';
import { customer } from '@/lib/customer';
import { canCancel, canPay } from '@/lib/order-status';
import { storeSelect } from '@/lib/store-select';
import { CartApi, maxQty, normalizePoints, OrderApi, type Cart } from '@/services/order.service';
import { MemberApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => {
  const React = jest.requireActual('react');
  return {
    router: { push: jest.fn(), back: jest.fn(), replace: jest.fn() },
    Stack: { Screen: () => null },
    useLocalSearchParams: () => mockParams,
    useFocusEffect: (cb: () => void | (() => void)) => React.useEffect(cb, [cb]),
  };
});
const { router } = jest.requireMock('expo-router');

const cart = (over: Partial<Cart> = {}): Cart => ({
  storeId: 's9',
  lines: [{ itemId: 'i1', name: 'ZZ Milk', salePrice: 2500, quantity: 2, lineTotal: 5000, available: true }],
  subtotal: 5000,
  deliveryFee: 3000,
  bagFee: 100,
  total: 8000,
  minimumReached: true,
  orderableNow: true,
  ...over,
});

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  storeSelect.reset({ id: 's9', name: 'ZZ', source: 'location' });
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
  mockParams = {};
});

describe('helpers', () => {
  it('quantity limit: 99 or the purchase limit', () => {
    expect(maxQty({ purchaseLimitQty: null })).toBe(99);
    expect(maxQty({ purchaseLimitQty: 3 })).toBe(3);
  });
  it('points: digits only, multiple of 10, capped by the balance (MIL_004 / MIL_005)', () => {
    expect(normalizePoints('1,234', 5000)).toBe(1230);
    expect(normalizePoints('9999', 505)).toBe(500);
    expect(normalizePoints('abc', 100)).toBe(0);
  });
  it('cancel only before payment (ORD_017), pay only while pending', () => {
    expect(canCancel('PENDING_PAYMENT')).toBe(true);
    expect(canCancel('PAYMENT_FAILED')).toBe(true);
    expect(canCancel('PAID')).toBe(false);
    expect(canPay('PAYMENT_FAILED')).toBe(false);
  });
});

describe('member gate', () => {
  it('a guest sees the login prompt instead of the cart', async () => {
    customer.reset({ status: 'guest', member: null });
    const get = jest.spyOn(CartApi, 'get');
    await render(<CartTab />);
    await fireEvent.press(screen.getByTestId('member-gate-go'));
    expect(router.push).toHaveBeenCalledWith('/account');
    expect(get).not.toHaveBeenCalled();
  });
});

describe('Cart', () => {
  it('+ / − set the quantity (the backend answers the full cart); minimum not reached blocks checkout', async () => {
    jest.spyOn(CartApi, 'get').mockResolvedValue(cart({ minimumReached: false, minOrderAmount: 15000 }));
    const setQty = jest.spyOn(CartApi, 'setQty').mockResolvedValue(cart({ lines: [{ itemId: 'i1', name: 'ZZ Milk', quantity: 3, lineTotal: 7500 }] }));
    await render(<CartTab />);
    expect(await screen.findByTestId('cart-minimum')).toHaveTextContent(/₩15,000/);
    expect(screen.getByTestId('cart-checkout')).toBeDisabled();
    await fireEvent.press(screen.getByTestId('cart-line-i1-plus'));
    expect(setQty).toHaveBeenCalledWith('s9', 'i1', 3);
    expect(await screen.findByTestId('cart-line-i1-qty')).toHaveTextContent('3');
  });

  it('a sold-out line is dimmed and cannot change; free delivery shows "Free"', async () => {
    jest.spyOn(CartApi, 'get').mockResolvedValue(
      cart({ lines: [{ itemId: 'i2', name: 'ZZ Egg', soldOut: true, quantity: 1 }, { itemId: 'i1', quantity: 1, available: true }], deliveryFee: 0 }),
    );
    await render(<CartTab />);
    expect(await screen.findByTestId('cart-line-i2-plus')).toBeDisabled();
    expect(screen.getByTestId('cart-delivery')).toHaveTextContent('Miễn phí');
  });

  it('ORD_002 (over the limit) is shown', async () => {
    jest.spyOn(CartApi, 'get').mockResolvedValue(cart());
    jest.spyOn(CartApi, 'setQty').mockRejectedValue(new ApiError(400, 'ORD_002', 'Tối đa 2 sản phẩm.'));
    await render(<CartTab />);
    await fireEvent.press(await screen.findByTestId('cart-line-i1-plus'));
    expect(await screen.findByTestId('cart-error')).toHaveTextContent('Tối đa 2 sản phẩm.');
  });
});

describe('Checkout', () => {
  beforeEach(() => {
    jest.spyOn(MemberApi, 'addresses').mockResolvedValue([
      { id: 'a1', label: 'Nhà', address1: 'Seoul', isDefault: true },
      { id: 'a2', label: 'Công ty', address1: 'Busan' },
    ]);
    jest.spyOn(OrderApi, 'mileage').mockResolvedValue({ balance: 1000 });
  });

  it('previews the coupon through the cart; a refused coupon shows a readable text', async () => {
    const get = jest.spyOn(CartApi, 'get').mockImplementation(async (_s, p) => (p?.couponCode ? cart({ couponCode: p.couponCode, couponError: 'CPN_007' }) : cart()));
    await render(<Checkout />);
    await fireEvent.changeText(await screen.findByTestId('co-coupon'), 'zz10');
    await fireEvent.press(screen.getByTestId('co-coupon-apply'));
    await waitFor(() => expect(get).toHaveBeenLastCalledWith('s9', { couponCode: 'ZZ10', usePoints: 0 }));
    expect(await screen.findByText('Mã coupon không hợp lệ.')).toBeOnTheScreen();
  });

  it('places with the default address, ALLOW and normalized points, then opens the order', async () => {
    jest.spyOn(CartApi, 'get').mockResolvedValue(cart());
    const place = jest.spyOn(OrderApi, 'place').mockResolvedValue({ orderNo: 'HE-20261202-000001' });
    await render(<Checkout />);
    await fireEvent.changeText(await screen.findByTestId('co-points'), '555');
    await fireEvent.press(screen.getByTestId('co-place'));
    await waitFor(() => expect(place).toHaveBeenCalledWith('s9', { addressId: 'a1', substitution: 'ALLOW', note: undefined, couponCode: undefined, usePoints: 550 }));
    expect(router.replace).toHaveBeenCalledWith({ pathname: '/orders/[orderNo]', params: { orderNo: 'HE-20261202-000001' } });
  });

  it('ORD_014 (an order already waits for payment) offers to open it', async () => {
    jest.spyOn(CartApi, 'get').mockResolvedValue(cart());
    jest.spyOn(OrderApi, 'place').mockRejectedValue(new ApiError(400, 'ORD_014', 'Đơn HE-20261202-000007 đang chờ thanh toán.'));
    await render(<Checkout />);
    await fireEvent.press(await screen.findByTestId('co-place'));
    await fireEvent.press(await screen.findByTestId('co-open-pending'));
    expect(router.replace).toHaveBeenCalledWith({ pathname: '/orders/[orderNo]', params: { orderNo: 'HE-20261202-000007' } });
  });
});

describe('Order detail', () => {
  it('pending: pay starts the Smartro preparation and explains the mobile PG is not ready; cancel after confirm', async () => {
    mockParams = { orderNo: 'HE-1' };
    const get = jest
      .spyOn(OrderApi, 'get')
      .mockResolvedValueOnce({ orderNo: 'HE-1', status: 'PENDING_PAYMENT', total: 8000, lines: [] })
      .mockResolvedValue({ orderNo: 'HE-1', status: 'CANCELLED', total: 8000, lines: [] });
    const prepare = jest.spyOn(OrderApi, 'preparePayment').mockResolvedValue({ moid: 'm1', formParams: {} });
    const cancel = jest.spyOn(OrderApi, 'cancel').mockResolvedValue({ orderNo: 'HE-1', status: 'CANCELLED' });
    jest.spyOn(Alert, 'alert').mockImplementation((_t, _m, buttons) => buttons?.[1]?.onPress?.());
    await render(<OrderDetail />);
    await fireEvent.press(await screen.findByTestId('order-pay'));
    expect(prepare).toHaveBeenCalledWith('HE-1');
    expect(await screen.findByTestId('order-pay-note')).toBeOnTheScreen();
    await fireEvent.press(screen.getByTestId('order-cancel'));
    await waitFor(() => expect(screen.getByTestId('order-status')).toHaveTextContent('Đã huỷ'));
    expect(cancel).toHaveBeenCalledWith('HE-1');
    expect(get).toHaveBeenCalledTimes(2);
  });

  it('paid: delivery status shown, no pay / cancel button', async () => {
    mockParams = { orderNo: 'HE-2' };
    jest.spyOn(OrderApi, 'get').mockResolvedValue({ orderNo: 'HE-2', status: 'PAID', deliveryStatus: 'PICKED_UP', lines: [] });
    await render(<OrderDetail />);
    expect(await screen.findByTestId('order-delivery')).toHaveTextContent('Giao hàng: Đã lấy hàng');
    expect(screen.queryByTestId('order-pay')).toBeNull();
    expect(screen.queryByTestId('order-cancel')).toBeNull();
  });
});

describe('Add to cart', () => {
  it('guest → login; member → sets the chosen quantity; N+1 badge from the plus-one list', async () => {
    customer.reset({ status: 'guest', member: null });
    const { unmount } = await render(<AddToCart storeId="s9" item={{ itemId: 'i1', purchaseLimitQty: 2 }} />);
    await fireEvent.press(screen.getByTestId('item-add'));
    expect(router.push).toHaveBeenCalledWith('/account');
    await unmount();

    customer.reset({ status: 'member', member: { customerId: 'c1' } });
    jest.spyOn(CartApi, 'plusOne').mockResolvedValue([{ id: 'p1', name: 'ZZ 2+1', buyQty: 2, itemIds: ['i1'] }]);
    const setQty = jest.spyOn(CartApi, 'setQty').mockResolvedValue(cart());
    await render(<AddToCart storeId="s9" item={{ itemId: 'i1', purchaseLimitQty: 2 }} />);
    expect(await screen.findByTestId('item-plus-one')).toHaveTextContent(/2\+1/);
    await fireEvent.press(screen.getByTestId('item-qty-plus'));
    expect(screen.getByTestId('item-qty-plus')).toBeDisabled(); // limit 2
    await fireEvent.press(screen.getByTestId('item-add'));
    expect(setQty).toHaveBeenCalledWith('s9', 'i1', 2);
    expect(await screen.findByTestId('item-add-msg')).toHaveTextContent('Đã thêm vào giỏ');
  });
});
