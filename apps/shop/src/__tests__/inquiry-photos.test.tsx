import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import * as ImagePicker from 'expo-image-picker';

import InquiryDetail from '@/app/inquiries/[id]';
import { customer } from '@/lib/customer';
import { InquiryApi, MAX_PHOTO_BYTES, photoFile } from '@/services/feedback.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-image-picker', () => ({ launchImageLibraryAsync: jest.fn() }));
jest.mock('expo-router', () => ({
  router: { push: jest.fn(), back: jest.fn(), replace: jest.fn() },
  Stack: { Screen: () => null },
  useLocalSearchParams: () => ({ id: 'q1' }),
}));
const picker = ImagePicker as jest.Mocked<typeof ImagePicker>;

const open = { id: 'q1', kind: 'ONE_TO_ONE' as const, title: 'ZZ Trứng vỡ', body: 'x', status: 'OPEN' as const, photos: [{ id: 'p1', viewUrl: 'https://media/p1' }] };

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  customer.reset({ status: 'member', member: { customerId: 'c1' } });
});

describe('photoFile', () => {
  it('keeps the picker name / type; falls back to the uri extension, then JPEG', () => {
    expect(photoFile({ uri: 'file:///a/IMG_1.png', fileName: 'IMG_1.png', mimeType: 'image/png' })).toEqual({ uri: 'file:///a/IMG_1.png', name: 'IMG_1.png', type: 'image/png' });
    expect(photoFile({ uri: 'file:///a/x.webp', fileName: null, mimeType: null })).toEqual({ uri: 'file:///a/x.webp', name: 'photo.webp', type: 'image/webp' });
    expect(photoFile({ uri: 'content://media/42' })).toEqual({ uri: 'content://media/42', name: 'photo.jpg', type: 'image/jpeg' });
  });

  it('refuses other types and files over 10 MB before uploading', () => {
    expect(photoFile({ uri: 'file:///a/x.heic', mimeType: 'image/heic' })).toBe('iq.photoType');
    expect(photoFile({ uri: 'file:///a/x.jpg', fileSize: MAX_PHOTO_BYTES + 1 })).toBe('iq.photoSize');
  });
});

describe('1:1 question photos', () => {
  it('open question: picks up to the 4 slots left, uploads each, reloads', async () => {
    const get = jest.spyOn(InquiryApi, 'get').mockResolvedValue(open);
    const attach = jest.spyOn(InquiryApi, 'attach').mockResolvedValue(open);
    picker.launchImageLibraryAsync.mockResolvedValue({
      canceled: false,
      assets: [
        { uri: 'file:///a/1.jpg', fileName: '1.jpg', mimeType: 'image/jpeg', width: 1, height: 1 },
        { uri: 'file:///a/2.heic', fileName: '2.heic', mimeType: 'image/heic', width: 1, height: 1 },
      ],
    } as never);
    await render(<InquiryDetail />);
    await fireEvent.press(await screen.findByTestId('inquiry-add-photos'));
    await waitFor(() => expect(attach).toHaveBeenCalledTimes(1));
    expect(picker.launchImageLibraryAsync).toHaveBeenCalledWith(expect.objectContaining({ mediaTypes: ['images'], allowsMultipleSelection: true, selectionLimit: 4 }));
    expect(attach).toHaveBeenCalledWith('q1', { uri: 'file:///a/1.jpg', name: '1.jpg', type: 'image/jpeg' });
    expect(await screen.findByText('Chỉ nhận ảnh JPG, PNG, WEBP hoặc GIF.')).toBeOnTheScreen();
    await waitFor(() => expect(get).toHaveBeenCalledTimes(2));
  });

  it('cancelled picker: nothing uploaded; remove a photo; backend refusal shown', async () => {
    jest.spyOn(InquiryApi, 'get').mockResolvedValue(open);
    const attach = jest.spyOn(InquiryApi, 'attach');
    jest.spyOn(InquiryApi, 'detach').mockRejectedValue(new ApiError(400, 'INQ_002', 'Câu hỏi đã được trả lời.'));
    picker.launchImageLibraryAsync.mockResolvedValue({ canceled: true, assets: null } as never);
    await render(<InquiryDetail />);
    await fireEvent.press(await screen.findByTestId('inquiry-add-photos'));
    expect(attach).not.toHaveBeenCalled();
    await fireEvent.press(screen.getByTestId('inquiry-photo-p1-remove'));
    expect(await screen.findByTestId('inquiry-error-text')).toHaveTextContent('Câu hỏi đã được trả lời.');
  });

  it('5 photos: no add button; answered or product question: no photo actions', async () => {
    const five = { ...open, photos: Array.from({ length: 5 }, (_, i) => ({ id: `p${i}`, viewUrl: `https://media/p${i}` })) };
    jest.spyOn(InquiryApi, 'get').mockResolvedValueOnce(five).mockResolvedValueOnce({ ...open, status: 'ANSWERED', answer: 'OK' }).mockResolvedValueOnce({ ...open, kind: 'PRODUCT' });
    await render(<InquiryDetail />);
    expect(await screen.findByTestId('inquiry-photos-full')).toBeOnTheScreen();
    await render(<InquiryDetail />);
    expect(await screen.findByTestId('inquiry-answer')).toBeOnTheScreen();
    expect(screen.queryByTestId('inquiry-add-photos')).toBeNull();
    expect(screen.queryByTestId('inquiry-photo-p1-remove')).toBeNull();
    await render(<InquiryDetail />);
    expect(await screen.findByTestId('inquiry-waiting')).toBeOnTheScreen();
    expect(screen.queryByTestId('inquiry-add-photos')).toBeNull();
  });
});
