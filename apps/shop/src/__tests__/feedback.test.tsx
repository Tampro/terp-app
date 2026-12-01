import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import InquiryDetail from '@/app/inquiries/[id]';
import Ask from '@/app/inquiries/ask';
import WriteReview from '@/app/reviews/write';
import { ItemFeedback } from '@/components/item-feedback';
import { customer } from '@/lib/customer';
import { InquiryApi, ReviewApi, reviewProblem } from '@/services/feedback.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({
  router: { push: jest.fn(), back: jest.fn(), replace: jest.fn() },
  Stack: { Screen: () => null },
  useLocalSearchParams: () => mockParams,
  useFocusEffect: () => undefined,
}));
const { router } = jest.requireMock('expo-router');

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
  mockParams = {};
});

describe('reviewProblem', () => {
  it('rating 1–5 and at least 10 characters (trimmed)', () => {
    expect(reviewProblem(0, 'long enough text')).toBe('rv.pickRating');
    expect(reviewProblem(5, '  short   ')).toBe('rv.tooShort');
    expect(reviewProblem(4, 'Tươi và đóng gói kỹ')).toBeNull();
  });
});

describe('Write review', () => {
  it('checks the form, then posts order + item + rating + trimmed text and goes back', async () => {
    mockParams = { orderNo: 'HE-9', itemId: '11', itemName: 'ZZ Milk' };
    const write = jest.spyOn(ReviewApi, 'write').mockResolvedValue({ id: 'r1' });
    await render(<WriteReview />);
    await fireEvent.press(screen.getByTestId('review-submit'));
    expect(await screen.findByTestId('review-error')).toHaveTextContent('Hãy chọn số sao.');
    await fireEvent.press(screen.getByTestId('review-rating-4'));
    await fireEvent.changeText(screen.getByTestId('review-content'), '  Sữa tươi, giao nhanh  ');
    await fireEvent.press(screen.getByTestId('review-submit'));
    await waitFor(() => expect(write).toHaveBeenCalledWith({ orderNo: 'HE-9', itemId: '11', rating: 4, content: 'Sữa tươi, giao nhanh' }));
    expect(router.back).toHaveBeenCalled();
  });

  it('edit: PUT with the current values; backend refusal (REV_005) shown', async () => {
    mockParams = { id: 'r1', rating: '3', content: 'Bình thường thôi ạ' };
    const edit = jest.spyOn(ReviewApi, 'edit').mockRejectedValue(new ApiError(400, 'REV_005', 'Đã quá hạn sửa.'));
    await render(<WriteReview />);
    await fireEvent.press(screen.getByTestId('review-submit'));
    await waitFor(() => expect(edit).toHaveBeenCalledWith('r1', { rating: 3, content: 'Bình thường thôi ạ' }));
    expect(await screen.findByTestId('review-error')).toHaveTextContent('Đã quá hạn sửa.');
  });
});

describe('Ask', () => {
  it('1:1 needs topic + title + text; sends with the order number', async () => {
    mockParams = { orderNo: 'HE-9' };
    const ask = jest.spyOn(InquiryApi, 'ask').mockResolvedValue({ id: 'q1' });
    await render(<Ask />);
    await fireEvent.changeText(screen.getByTestId('ask-body'), 'Trứng bị vỡ');
    await fireEvent.press(screen.getByTestId('ask-submit'));
    expect(await screen.findByTestId('ask-error')).toHaveTextContent('Hãy điền đủ các mục.');
    await fireEvent.press(screen.getByTestId('ask-cat-CLAIM'));
    await fireEvent.changeText(screen.getByTestId('ask-title'), ' ZZ Trứng vỡ ');
    await fireEvent.press(screen.getByTestId('ask-submit'));
    await waitFor(() =>
      expect(ask).toHaveBeenCalledWith({ kind: 'ONE_TO_ONE', category: 'CLAIM', title: 'ZZ Trứng vỡ', body: 'Trứng bị vỡ', orderNo: 'HE-9' }),
    );
  });

  it('product question: store + item + secret, no title / topic', async () => {
    mockParams = { storeId: '7', itemId: '11', itemName: 'ZZ Milk' };
    const ask = jest.spyOn(InquiryApi, 'ask').mockResolvedValue({ id: 'q2' });
    await render(<Ask />);
    expect(screen.queryByTestId('ask-title')).toBeNull();
    await fireEvent.changeText(screen.getByTestId('ask-body'), 'Hạn dùng bao lâu?');
    await fireEvent(screen.getByTestId('ask-secret'), 'valueChange', true);
    await fireEvent.press(screen.getByTestId('ask-submit'));
    await waitFor(() => expect(ask).toHaveBeenCalledWith({ kind: 'PRODUCT', storeId: '7', itemId: '11', body: 'Hạn dùng bao lâu?', secret: true }));
  });
});

describe('Question detail', () => {
  it('answered: answer shown, no delete', async () => {
    mockParams = { id: 'q1' };
    jest.spyOn(InquiryApi, 'get').mockResolvedValue({ id: 'q1', kind: 'ONE_TO_ONE', title: 'ZZ', body: 'x', status: 'ANSWERED', answer: 'Đã hoàn tiền' });
    await render(<InquiryDetail />);
    expect(await screen.findByTestId('inquiry-answer')).toHaveTextContent(/Đã hoàn tiền/);
    expect(screen.queryByTestId('inquiry-delete')).toBeNull();
  });

  it('open: waiting note + delete button', async () => {
    mockParams = { id: 'q1' };
    jest.spyOn(InquiryApi, 'get').mockResolvedValue({ id: 'q1', kind: 'ONE_TO_ONE', title: 'ZZ', body: 'x', status: 'OPEN', photos: [{ id: 'p1', viewUrl: null }] });
    await render(<InquiryDetail />);
    expect(await screen.findByTestId('inquiry-waiting')).toBeOnTheScreen();
    expect(screen.getByText('Không xem được ảnh')).toBeOnTheScreen();
    expect(screen.getByTestId('inquiry-delete')).toBeOnTheScreen();
  });
});

describe('Item feedback', () => {
  it('guest: hint only, no API call', async () => {
    customer.reset({ status: 'guest', member: null });
    const spy = jest.spyOn(ReviewApi, 'forItem');
    await render(<ItemFeedback storeId="7" itemId="11" />);
    expect(screen.getByTestId('item-feedback-guest')).toBeOnTheScreen();
    expect(spy).not.toHaveBeenCalled();
  });

  it('member: summary, reviews, "all" link, secret question text hidden', async () => {
    jest.spyOn(ReviewApi, 'forItem').mockResolvedValue({
      summary: { average: 4.5, count: 8 },
      reviews: { content: [{ id: 'r1', rating: 5, content: 'Rất ngon', author: 'H**' }], last: false },
    });
    jest.spyOn(InquiryApi, 'questions').mockResolvedValue({ content: [{ id: 'q1', authorName: 'K**', secret: true, body: null, status: 'OPEN' }], last: true });
    await render(<ItemFeedback storeId="7" itemId="11" itemName="ZZ Milk" />);
    expect(await screen.findByTestId('item-rating')).toHaveTextContent('4.5 (8)');
    expect(screen.getByTestId('review-r1')).toHaveTextContent(/Rất ngon/);
    expect(screen.getByTestId('question-q1')).toHaveTextContent(/Đây là câu hỏi bí mật\./);
    await fireEvent.press(screen.getByTestId('item-reviews-all'));
    expect(router.push).toHaveBeenCalledWith({ pathname: '/reviews/item', params: { itemId: '11', name: 'ZZ Milk' } });
  });
});
