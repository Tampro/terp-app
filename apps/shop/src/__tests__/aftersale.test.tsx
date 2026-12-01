import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import Aftersale from '@/app/orders/aftersale';
import { GradeCard, nextKey } from '@/components/grade-card';
import { customer } from '@/lib/customer';
import { AftersaleApi, pickedLines } from '@/services/aftersale.service';
import { OrderApi } from '@/services/order.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({
  router: { push: jest.fn(), back: jest.fn(), replace: jest.fn() },
  Stack: { Screen: () => null },
  useLocalSearchParams: () => mockParams,
}));
const { router } = jest.requireMock('expo-router');

const order = { orderNo: 'HE-9', lines: [{ itemId: 'i1', name: 'ZZ Milk', quantity: 3, cancelledQuantity: 1 }, { itemId: 'i2', name: 'ZZ Egg', quantity: 1 }] };

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
  mockParams = { orderNo: 'HE-9', kind: 'return' };
});

describe('pickedLines', () => {
  it('keeps picked lines only, capped by ordered − cancelled', () => {
    expect(pickedLines(order, { i1: 5, i2: 0 })).toEqual([{ itemId: 'i1', quantity: 2 }]);
    expect(pickedLines(order, {})).toEqual([]);
  });
});

describe('Return / exchange request', () => {
  it('needs at least one item; sends reason, note and lines, then goes back', async () => {
    jest.spyOn(OrderApi, 'get').mockResolvedValue(order);
    const req = jest.spyOn(AftersaleApi, 'requestReturn').mockResolvedValue({ returnNo: 'RQ-1' });
    await render(<Aftersale />);
    await fireEvent.press(await screen.findByTestId('as-submit'));
    expect(await screen.findByTestId('as-error')).toHaveTextContent('Hãy chọn ít nhất một sản phẩm.');
    await fireEvent.press(screen.getByTestId('as-line-i1-plus'));
    await fireEvent.press(screen.getByTestId('as-line-i1-plus'));
    expect(screen.getByTestId('as-line-i1-plus')).toBeDisabled(); // 3 ordered − 1 cancelled
    await fireEvent.press(screen.getByTestId('as-reason-DEFECT'));
    await fireEvent.changeText(screen.getByTestId('as-note'), ' bị vỡ ');
    await fireEvent.press(screen.getByTestId('as-submit'));
    await waitFor(() => expect(req).toHaveBeenCalledWith('HE-9', { reason: 'DEFECT', note: 'bị vỡ', lines: [{ itemId: 'i1', quantity: 2 }] }));
    expect(router.back).toHaveBeenCalled();
  });

  it('exchange: "changed my mind" is not offered (EXC_001); backend errors shown', async () => {
    mockParams = { orderNo: 'HE-9', kind: 'exchange' };
    jest.spyOn(OrderApi, 'get').mockResolvedValue(order);
    jest.spyOn(AftersaleApi, 'requestExchange').mockRejectedValue(new ApiError(400, 'RET_002', 'Đã quá 30 ngày.'));
    await render(<Aftersale />);
    expect(await screen.findByTestId('as-reason-DEFECT')).toBeOnTheScreen();
    expect(screen.queryByTestId('as-reason-CHANGE_OF_MIND')).toBeNull();
    await fireEvent.press(screen.getByTestId('as-line-i2-plus'));
    await fireEvent.press(screen.getByTestId('as-submit'));
    expect(await screen.findByTestId('as-error')).toHaveTextContent('Đã quá 30 ngày.');
  });
});

describe('Grade card', () => {
  it('current grade and what is missing for the next one', async () => {
    jest.spyOn(AftersaleApi, 'grade').mockResolvedValue({ grade: 'SILVER', next: { grade: 'GOLD', spendMissing: 50000, ordersMissing: 2 }, running: { spend: 150000, orders: 4 } });
    await render(<GradeCard />);
    expect(await screen.findByTestId('grade-name')).toHaveTextContent('Silver');
    expect(screen.getByTestId('grade-next')).toHaveTextContent('Còn ₩50,000 và 2 đơn nữa để lên Gold');
  });

  it('only what is still missing (both conditions are needed)', () => {
    expect(nextKey(9000, 0)).toBe('gr.nextSpend');
    expect(nextKey(0, 2)).toBe('gr.nextOrders');
    expect(nextKey(1, 1)).toBe('gr.nextBoth');
  });
});
