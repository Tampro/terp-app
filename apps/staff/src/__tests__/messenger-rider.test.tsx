import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Alert, Linking } from 'react-native';

import Chat from '@/app/(tabs)/chat';
import Rider from '@/app/(tabs)/rider';
import ChatScreen from '@/app/chat/[userId]';
import DeliveryDetail from '@/app/rider/[id]';
import { colleagues } from '@/lib/colleagues';
import { session } from '@/lib/session';
import { ColleagueApi, MessengerApi, sortConversations } from '@/services/messenger.service';
import { mapUrl, nextAction, RiderApi, telUrl } from '@/services/rider.service';

jest.mock('react-native-safe-area-context', () => {
  const actual = jest.requireActual('react-native-safe-area-context');
  return { ...actual, useSafeAreaInsets: () => ({ top: 0, bottom: 0, left: 0, right: 0 }) };
});
jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => {
  const React = jest.requireActual('react');
  return {
    router: { push: jest.fn(), back: jest.fn() },
    Stack: { Screen: () => null },
    useLocalSearchParams: () => mockParams,
    // focus effect = mount / unmount effect in tests
    useFocusEffect: (cb: () => void | (() => void)) => React.useEffect(cb, [cb]),
  };
});

const page = <T,>(content: T[], last = true) => ({ content, last });

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  session.reset({ status: 'signedIn', me: { username: 'zz_user', permissions: ['MESSENGER_USE', 'DELIVERY_RIDE'] } });
  colleagues.clear();
  mockParams = {};
});

describe('helpers', () => {
  it('pinned conversations first, backend order kept otherwise', () => {
    expect(sortConversations([{ userId: 'a' }, { userId: 'b', pinned: true }, { userId: 'c' }]).map((c) => c.userId)).toEqual(['b', 'a', 'c']);
  });
  it('rider: next action, map (https, needs both coordinates), tel', () => {
    expect(nextAction('ASSIGNED')).toBe('pickUp');
    expect(nextAction('PICKED_UP')).toBe('deliver');
    expect(nextAction('DELIVERED')).toBeNull();
    expect(mapUrl({ lat: '37.5665', lon: 126.978 })).toBe('https://www.google.com/maps/search/?api=1&query=37.5665,126.978');
    expect(mapUrl({ lat: null, lon: 1 })).toBeNull();
    expect(telUrl('010-1234-5678')).toBe('tel:01012345678');
    expect(telUrl('')).toBeNull();
  });
});

describe('Chat list', () => {
  it('shows colleague names (ids only in the messenger DTO), unread count and "You:" prefix', async () => {
    jest.spyOn(MessengerApi, 'conversations').mockResolvedValue(
      page([{ userId: '7', unreadCount: 2, lastMessage: { body: 'Chào bạn', mine: true, createdDate: '2026-12-01T02:00:00Z' } }]),
    );
    jest.spyOn(ColleagueApi, 'get').mockResolvedValue({ id: '7', fullName: 'ZZ Lê C' });
    await render(<Chat />);
    expect(await screen.findByText('ZZ Lê C')).toBeOnTheScreen();
    expect(screen.getByTestId('chat-conv-7-unread')).toHaveTextContent('2');
    expect(screen.getByText('Bạn: Chào bạn')).toBeOnTheScreen();
  });

  it('SUP_028 (no company account) → explanation', async () => {
    jest.spyOn(MessengerApi, 'conversations').mockRejectedValue(new ApiError(403, 'SUP_028', 'x'));
    await render(<Chat />);
    expect(await screen.findByTestId('chat-not-allowed')).toBeOnTheScreen();
  });

  it('typing a keyword searches colleagues', async () => {
    jest.spyOn(MessengerApi, 'conversations').mockResolvedValue(page([]));
    const search = jest.spyOn(ColleagueApi, 'search').mockResolvedValue(page([{ id: '9', username: 'zz.d', fullName: 'ZZ Phạm D' }]));
    await render(<Chat />);
    await fireEvent.changeText(await screen.findByTestId('chat-search'), 'pham');
    expect(await screen.findByTestId('chat-colleague-9')).toHaveTextContent(/ZZ Phạm D/);
    expect(search).toHaveBeenCalledWith('pham');
  });
});

describe('Chat screen', () => {
  it('loads newest messages, marks incoming unread as read, sends a trimmed message', async () => {
    mockParams = { userId: '7' };
    jest.spyOn(ColleagueApi, 'get').mockResolvedValue({ id: '7', fullName: 'ZZ Lê C' });
    jest.spyOn(MessengerApi, 'messages').mockResolvedValue(
      page([{ id: 'm1', body: 'Hi', mine: false, seen: false, createdDate: '2026-12-01T02:00:00Z' }]),
    );
    const read = jest.spyOn(MessengerApi, 'markRead').mockResolvedValue({ marked: 1 });
    jest.spyOn(MessengerApi, 'presence').mockResolvedValue(null);
    const send = jest.spyOn(MessengerApi, 'send').mockResolvedValue({ id: 'm2', body: 'Ok', mine: true, createdDate: '2026-12-01T02:01:00Z' });
    await render(<ChatScreen />);
    expect(await screen.findByTestId('chat-msg-m1')).toBeOnTheScreen();
    await waitFor(() => expect(read).toHaveBeenCalledWith('7'));
    await fireEvent.changeText(screen.getByTestId('chat-input'), '  Ok ');
    await fireEvent.press(screen.getByTestId('chat-send'));
    expect(await screen.findByTestId('chat-msg-m2')).toBeOnTheScreen();
    expect(send).toHaveBeenCalledWith('7', 'Ok');
  });

  it('a send error (SUP_029 not an active colleague) is shown, the text stays', async () => {
    mockParams = { userId: '7' };
    jest.spyOn(ColleagueApi, 'get').mockResolvedValue({ id: '7' });
    jest.spyOn(MessengerApi, 'messages').mockResolvedValue(page([]));
    jest.spyOn(MessengerApi, 'presence').mockResolvedValue(null);
    jest.spyOn(MessengerApi, 'send').mockRejectedValue(new ApiError(400, 'SUP_029', 'Người nhận không còn hoạt động.'));
    await render(<ChatScreen />);
    await fireEvent.changeText(await screen.findByTestId('chat-input'), 'Xin chào');
    await fireEvent.press(screen.getByTestId('chat-send'));
    expect(await screen.findByTestId('chat-send-error')).toHaveTextContent('Người nhận không còn hoạt động.');
    expect(screen.getByTestId('chat-input').props.value).toBe('Xin chào');
  });
});

describe('Rider', () => {
  it('"to do" merges ASSIGNED and PICKED_UP, newest first', async () => {
    const list = jest.spyOn(RiderApi, 'list').mockImplementation(async (_p, status) =>
      page(status === 'PICKED_UP' ? [{ id: '3', orderNo: 'HE-3', status: 'PICKED_UP' as const }] : [{ id: '5', orderNo: 'HE-5', status: 'ASSIGNED' as const }]),
    );
    await render(<Rider />);
    expect(await screen.findByTestId('rider-row-5')).toBeOnTheScreen();
    expect(screen.getByTestId('rider-row-3')).toBeOnTheScreen();
    expect(list).toHaveBeenCalledWith(0, 'ASSIGNED');
    expect(list).toHaveBeenCalledWith(0, 'PICKED_UP');
  });

  it('detail: plain phone + call, confirm then pick up, reloads', async () => {
    mockParams = { id: '5' };
    const detail = jest
      .spyOn(RiderApi, 'detail')
      .mockResolvedValueOnce({
        delivery: { id: '5', orderNo: 'HE-5', status: 'ASSIGNED' },
        destination: { recipientName: 'ZZ Kim', phone: '010-1234-5678', address1: 'Seoul', lines: [{ name: 'ZZ Sữa', quantity: 2 }] },
      })
      .mockResolvedValue({ delivery: { id: '5', orderNo: 'HE-5', status: 'PICKED_UP' }, destination: {} });
    const pick = jest.spyOn(RiderApi, 'pickUp').mockResolvedValue({ id: '5', status: 'PICKED_UP' });
    const call = jest.spyOn(Linking, 'openURL').mockResolvedValue(undefined);
    jest.spyOn(Alert, 'alert').mockImplementation((_t, _m, buttons) => buttons?.[1]?.onPress?.());
    await render(<DeliveryDetail />);
    await fireEvent.press(await screen.findByTestId('rider-call'));
    expect(call).toHaveBeenCalledWith('tel:01012345678');
    await fireEvent.press(screen.getByTestId('rider-action'));
    await waitFor(() => expect(screen.getByTestId('rider-status')).toHaveTextContent('Đã lấy hàng'));
    expect(pick).toHaveBeenCalledWith('5');
    expect(detail).toHaveBeenCalledTimes(2);
  });

  it('DLV_006 (changed meanwhile) explains and reloads', async () => {
    mockParams = { id: '5' };
    const detail = jest.spyOn(RiderApi, 'detail').mockResolvedValue({ delivery: { id: '5', orderNo: 'HE-5', status: 'ASSIGNED' }, destination: {} });
    jest.spyOn(RiderApi, 'pickUp').mockRejectedValue(new ApiError(409, 'DLV_006', 'x'));
    jest.spyOn(Alert, 'alert').mockImplementation((_t, _m, buttons) => buttons?.[1]?.onPress?.());
    await render(<DeliveryDetail />);
    await fireEvent.press(await screen.findByTestId('rider-action'));
    expect(await screen.findByTestId('rider-error')).toHaveTextContent(/vừa được thay đổi/);
    expect(detail).toHaveBeenCalledTimes(2);
  });
});
