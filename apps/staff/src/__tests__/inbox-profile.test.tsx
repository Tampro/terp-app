import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import Inbox from '@/app/(tabs)/inbox';
import ChangePassword from '@/app/profile/password';
import { formatAmount, formatDate, formatInstant, formatTime } from '@/lib/format';
import { getProfileSchema } from '@/lib/schemas';
import { session } from '@/lib/session';
import { unread } from '@/lib/unread';
import { FeedApi, MeApi } from '@/services/staff.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-router', () => ({ router: { push: jest.fn(), back: jest.fn() }, Stack: { Screen: () => null } }));

const t = (k: string) => k;

beforeEach(() => {
  jest.restoreAllMocks();
  languageStore.reset('vi');
  session.reset({ status: 'signedIn', me: { username: 'zz_user' } });
  unread.set(0);
});

describe('Inbox', () => {
  const page = (content: object[], last = true) => ({ content, last, page: 0 });

  it('lists items, tapping an unread one marks it read (list + badge)', async () => {
    jest.spyOn(FeedApi, 'list').mockResolvedValue(page([{ id: '5', title: 'ZZ Đơn nghỉ đã duyệt', read: false, createdAt: '2026-12-01T03:00:00Z' }]));
    const read = jest.spyOn(FeedApi, 'read').mockResolvedValue({});
    jest.spyOn(FeedApi, 'unreadCount').mockResolvedValue({ count: 0 });
    unread.set(1);
    await render(<Inbox />);
    await fireEvent.press(await screen.findByTestId('inbox-item-5'));
    expect(read).toHaveBeenCalledWith('5');
    expect(unread.get()).toBe(0);
  });

  it('"unread only" asks the backend with unreadOnly=true; "load more" appends without duplicates', async () => {
    const list = jest
      .spyOn(FeedApi, 'list')
      .mockResolvedValueOnce(page([{ id: '3', title: 'a' }, { id: '2', title: 'b' }], false))
      .mockResolvedValueOnce(page([{ id: '2', title: 'b' }, { id: '1', title: 'c' }]))
      .mockResolvedValue(page([]));
    await render(<Inbox />);
    await fireEvent.press(await screen.findByTestId('inbox-more'));
    await waitFor(() => expect(screen.getByText('c')).toBeOnTheScreen());
    expect(screen.getAllByText('b')).toHaveLength(1);
    await fireEvent.press(screen.getByTestId('inbox-filter'));
    await waitFor(() => expect(list).toHaveBeenLastCalledWith(0, true));
  });

  it('NTF_007 (not a company user) → an explanation, not an error', async () => {
    jest.spyOn(FeedApi, 'list').mockRejectedValue(new ApiError(403, 'NTF_007', 'x'));
    await render(<Inbox />);
    expect(await screen.findByTestId('inbox-no-company')).toBeOnTheScreen();
  });

  it('"mark all as read" resets the badge and reloads', async () => {
    jest.spyOn(FeedApi, 'list').mockResolvedValue(page([{ id: '7', title: 'x', read: false }]));
    const all = jest.spyOn(FeedApi, 'readAll').mockResolvedValue({ marked: 1 });
    unread.set(4);
    await render(<Inbox />);
    await fireEvent.press(await screen.findByTestId('inbox-read-all'));
    expect(all).toHaveBeenCalled();
    expect(unread.get()).toBe(0);
  });
});

describe('ChangePassword', () => {
  it('success → every session ends: the app signs out', async () => {
    const change = jest.spyOn(MeApi, 'changePassword').mockResolvedValue(null);
    const signOut = jest.spyOn(session, 'signOut').mockResolvedValue(undefined);
    await render(<ChangePassword />);
    await fireEvent.changeText(screen.getByTestId('pw-current'), 'Old#2026');
    await fireEvent.changeText(screen.getByTestId('pw-new'), 'New#20260');
    await fireEvent.changeText(screen.getByTestId('pw-confirm'), 'New#20260');
    await fireEvent.press(screen.getByTestId('pw-submit'));
    await waitFor(() => expect(signOut).toHaveBeenCalled());
    expect(change).toHaveBeenCalledWith('Old#2026', 'New#20260', 'New#20260');
  });

  it('AUTH_017 (current password wrong) stays on the screen with the message', async () => {
    jest.spyOn(MeApi, 'changePassword').mockRejectedValue(new ApiError(400, 'AUTH_017', 'Mật khẩu hiện tại không đúng.'));
    const signOut = jest.spyOn(session, 'signOut');
    await render(<ChangePassword />);
    await fireEvent.changeText(screen.getByTestId('pw-current'), 'bad');
    await fireEvent.changeText(screen.getByTestId('pw-new'), 'New#20260');
    await fireEvent.changeText(screen.getByTestId('pw-confirm'), 'New#20260');
    await fireEvent.press(screen.getByTestId('pw-submit'));
    expect(await screen.findByTestId('pw-error')).toHaveTextContent('Mật khẩu hiện tại không đúng.');
    expect(signOut).not.toHaveBeenCalled();
  });
});

describe('profile schema (backend ProfileForm rules)', () => {
  const schema = getProfileSchema(t as never);
  it('mobile: empty or 3..30 of digits + ( ) - . space', () => {
    expect(schema.safeParse({ fullName: 'A', email: 'a@b.co', mobile: '' }).success).toBe(true);
    expect(schema.safeParse({ fullName: 'A', email: 'a@b.co', mobile: '+84 (90) 123-45.67' }).success).toBe(true);
    expect(schema.safeParse({ fullName: 'A', email: 'a@b.co', mobile: '12' }).success).toBe(false);
    expect(schema.safeParse({ fullName: 'A', email: 'a@b.co', mobile: '090abc' }).success).toBe(false);
  });
});

describe('format', () => {
  it('dates and times: LocalDate / LocalTime re-formatted, Instant in the company zone', () => {
    expect(formatDate('2026-12-03', 'vi')).toBe('03/12/2026');
    expect(formatDate(null, 'vi')).toBe('-');
    expect(formatTime('08:05:59')).toBe('08:05');
    // 2026-12-01T17:30Z = 02/12 00:30 in Ho Chi Minh, 02:30 in Seoul
    // (vi-VN writes the time first: "00:30 02/12/2026", so only the parts are checked)
    const hcm = formatInstant('2026-12-01T17:30:00Z', 'vi', 'Asia/Ho_Chi_Minh');
    expect(hcm).toContain('02/12/2026');
    expect(hcm).toContain('00:30');
    const seoul = formatInstant('2026-12-01T17:30:00Z', 'en', 'Asia/Seoul');
    expect(seoul).toContain('02/12/2026');
    expect(seoul).toContain('02:30');
  });
  it('amounts: number or string, at most 2 decimals', () => {
    expect(formatAmount('7.50')).toBe('7.5');
    expect(formatAmount(12)).toBe('12');
    expect(formatAmount(undefined)).toBe('-');
  });
});
