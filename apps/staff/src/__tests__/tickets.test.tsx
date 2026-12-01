import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import TicketDetailScreen from '@/app/tickets/[id]';
import { session } from '@/lib/session';
import { htmlToText, textToHtml, TicketApi } from '@/services/ticket.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({ router: { push: jest.fn() }, Stack: { Screen: () => null }, useLocalSearchParams: () => mockParams }));

beforeEach(() => {
  jest.restoreAllMocks();
  languageStore.reset('vi');
  session.reset({ status: 'signedIn', me: { username: 'zz', permissions: ['SUPPORT_TICKET_VIEW_OWN', 'SUPPORT_TICKET_MANAGE_OWN'] } });
  mockParams = { id: '8' };
});

describe('text ↔ html', () => {
  it('user text is escaped into paragraphs; backend HTML is shown as text', () => {
    expect(textToHtml('a <b> & "c"\nd\n\ne')).toBe('<p>a &lt;b&gt; &amp; &quot;c&quot;<br>d</p><p>e</p>');
    expect(htmlToText('<p>Xin chào</p><p>1 &lt; 2</p>')).toBe('Xin chào\n1 < 2');
  });
});

describe('Ticket detail', () => {
  it('shows description + replies and sends an escaped reply, then reloads', async () => {
    const get = jest.spyOn(TicketApi, 'get').mockResolvedValue({
      ticket: { id: '8', ticketNumber: 'TKT-000008', subject: 'ZZ Máy in hỏng', status: 'IN_PROGRESS' },
      description: '<p>Không in được</p>',
      replies: [{ id: 'r1', senderType: 'STAFF', senderName: 'IT', description: '<p>Đang kiểm tra</p>' }],
    });
    const reply = jest.spyOn(TicketApi, 'reply').mockResolvedValue({});
    await render(<TicketDetailScreen />);
    expect(await screen.findByText('Không in được')).toBeOnTheScreen();
    expect(screen.getByTestId('ticket-reply-r1')).toHaveTextContent(/Đang kiểm tra/);
    await fireEvent.changeText(screen.getByTestId('ticket-input'), ' Cảm ơn <3 ');
    await fireEvent.press(screen.getByTestId('ticket-send'));
    await waitFor(() => expect(reply).toHaveBeenCalledWith('8', 'Cảm ơn <3'));
    expect(get).toHaveBeenCalledTimes(2);
  });

  it('closed ticket: no reply box', async () => {
    jest.spyOn(TicketApi, 'get').mockResolvedValue({ ticket: { id: '8', status: 'CLOSED' }, replies: [] });
    await render(<TicketDetailScreen />);
    expect(await screen.findByTestId('ticket-closed')).toBeOnTheScreen();
    expect(screen.queryByTestId('ticket-input')).toBeNull();
  });

  it('SUP_004 (not mine / not found) → error with retry', async () => {
    jest.spyOn(TicketApi, 'get').mockRejectedValue(new ApiError(404, 'SUP_004', 'Không tìm thấy ticket.'));
    await render(<TicketDetailScreen />);
    expect(await screen.findByTestId('ticket-error')).toHaveTextContent(/Không tìm thấy ticket\./);
  });
});
