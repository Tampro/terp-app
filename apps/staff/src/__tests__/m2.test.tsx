import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Linking } from 'react-native';

import Approvals from '@/app/approvals';
import Calendar from '@/app/calendar';
import Documents from '@/app/documents';
import Interviews from '@/app/interviews';
import Records from '@/app/records';
import { daysBetween, monthRange } from '@/lib/dates';
import { errorText } from '@/lib/errors';
import { session } from '@/lib/session';
import { ApprovalsApi, CalendarApi, DocumentsApi, LifecycleApi } from '@/services/self-service.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
jest.mock('expo-router', () => ({ router: { push: jest.fn(), back: jest.fn() }, Stack: { Screen: () => null } }));

const page = <T,>(content: T[], last = true) => ({ content, last });
const tr = (k: string) => k;

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks(); // jest-expo's Linking.openURL is already a jest.fn: restore alone keeps its old calls
  languageStore.reset('vi');
  session.reset({ status: 'signedIn', me: { username: 'zz_user', permissions: [] } });
});

describe('errorText', () => {
  it('backend message as is; gateway 5xx without code → service unavailable; offline; never "HTTP 500"', () => {
    expect(errorText(new ApiError(400, 'ATT_055', 'Đã chấm công vào.'), tr as never)).toBe('Đã chấm công vào.');
    expect(errorText(new ApiError(500, undefined, 'HTTP 500'), tr as never)).toBe('state.serverError');
    expect(errorText(new ApiError(503, 'COMMON_002', 'Hệ thống bận.'), tr as never)).toBe('Hệ thống bận.');
    expect(errorText(new ApiError(0, 'NETWORK', 'Network request failed'), tr as never)).toBe('state.offline');
    expect(errorText(new Error('x'), tr as never)).toBe('state.unknownError');
  });
});

describe('dates', () => {
  it('month ranges across years and inclusive day lists', () => {
    expect(monthRange('2026-12-15', 1)).toMatchObject({ from: '2027-01-01', to: '2027-01-31', year: 2027, month: 1 });
    expect(monthRange('2028-03-01', -1)).toMatchObject({ from: '2028-02-01', to: '2028-02-29' });
    expect(daysBetween('2026-12-30', '2027-01-02')).toEqual(['2026-12-30', '2026-12-31', '2027-01-01', '2027-01-02']);
  });
});

describe('Documents (S-10)', () => {
  it('pending: acknowledge first; acknowledged: open the signed https link', async () => {
    jest.spyOn(DocumentsApi, 'my').mockResolvedValue(page([{ id: 'k1', document: { title: 'ZZ Nội quy 2026' }, status: 'PENDING' as const }]));
    jest.spyOn(DocumentsApi, 'acknowledge').mockResolvedValue({ id: 'k1', document: { title: 'ZZ Nội quy 2026' }, status: 'ACKNOWLEDGED' });
    jest.spyOn(DocumentsApi, 'download').mockResolvedValue({ url: 'https://media.example/signed?x=1' });
    const open = jest.spyOn(Linking, 'openURL').mockResolvedValue(undefined);
    await render(<Documents />);
    expect(screen.queryByTestId('doc-k1-open')).toBeNull();
    await fireEvent.press(await screen.findByTestId('doc-k1-ack'));
    await fireEvent.press(await screen.findByTestId('doc-k1-open'));
    await waitFor(() => expect(open).toHaveBeenCalledWith('https://media.example/signed?x=1'));
  });

  it('a non-https download link is not opened', async () => {
    jest.spyOn(DocumentsApi, 'my').mockResolvedValue(page([{ id: 'k2', status: 'ACKNOWLEDGED' as const }]));
    jest.spyOn(DocumentsApi, 'download').mockResolvedValue({ url: 'javascript:alert(1)' });
    const open = jest.spyOn(Linking, 'openURL');
    await render(<Documents />);
    await fireEvent.press(await screen.findByTestId('doc-k2-open'));
    expect(await screen.findByTestId('doc-k2-error')).toBeOnTheScreen();
    expect(open).not.toHaveBeenCalled();
  });
});

describe('Records (S-11)', () => {
  it('responds to a pending warning (required check, then the saved response shows)', async () => {
    jest.spyOn(LifecycleApi, 'myWarnings').mockResolvedValue(page([{ id: 'w1', subject: 'ZZ Đi muộn', status: 'PENDING' as const }]));
    jest.spyOn(LifecycleApi, 'myAwards').mockResolvedValue(page([]));
    const respond = jest
      .spyOn(LifecycleApi, 'respond')
      .mockResolvedValue({ id: 'w1', subject: 'ZZ Đi muộn', status: 'PENDING', employeeResponse: 'Tôi xin rút kinh nghiệm' });
    await render(<Records />);
    await fireEvent.press(await screen.findByTestId('warning-w1-respond'));
    await fireEvent.press(screen.getByTestId('warning-w1-send'));
    expect(respond).not.toHaveBeenCalled();
    await fireEvent.changeText(screen.getByTestId('warning-w1-input'), '  Tôi xin rút kinh nghiệm ');
    await fireEvent.press(screen.getByTestId('warning-w1-send'));
    expect(await screen.findByTestId('warning-w1-response')).toHaveTextContent('Tôi xin rút kinh nghiệm');
    expect(respond).toHaveBeenCalledWith('w1', 'Tôi xin rút kinh nghiệm');
  });

  it('no employee profile (EMP_041) → a note', async () => {
    jest.spyOn(LifecycleApi, 'myWarnings').mockRejectedValue(new ApiError(403, 'EMP_041', 'x'));
    jest.spyOn(LifecycleApi, 'myAwards').mockRejectedValue(new ApiError(403, 'EMP_041', 'x'));
    await render(<Records />);
    expect(await screen.findByTestId('warnings-note')).toBeOnTheScreen();
  });
});

describe('Calendar (S-12)', () => {
  it('groups by day (multi-day items on each day), all-day first, mentions hidden calendars', async () => {
    const range = jest.spyOn(CalendarApi, 'range').mockResolvedValue({
      events: [
        { kind: 'MEETING', id: 'm', title: 'ZZ Họp tuần', start: '2026-12-02', startTime: '09:00:00', endTime: '10:00:00' },
        { kind: 'HOLIDAY', id: 'h', title: 'ZZ Nghỉ bù', start: '2026-12-02', end: '2026-12-03', allDay: true },
      ],
      unavailable: { SALES_INVOICE: 'COMMON_004' },
    });
    await render(<Calendar />);
    expect(await screen.findByTestId('cal-day-2026-12-03')).toHaveTextContent(/ZZ Nghỉ bù/);
    expect(screen.getByTestId('cal-day-2026-12-02')).toHaveTextContent(/Cả ngày.*ZZ Nghỉ bù.*09:00–10:00.*ZZ Họp tuần/);
    expect(screen.getByTestId('cal-hidden')).toBeOnTheScreen();
    const [from, to] = range.mock.calls[0];
    expect(from.endsWith('-01')).toBe(true);
    expect(to >= from).toBe(true);
  });
});

describe('Interviews (S-12b)', () => {
  it('REC_069 (no employee profile) → a note', async () => {
    jest.spyOn(CalendarApi, 'myInterviews').mockRejectedValue(new ApiError(404, 'REC_069', 'x'));
    await render(<Interviews />);
    expect(await screen.findByTestId('interviews-note')).toBeOnTheScreen();
  });
});

describe('Approvals (S-13)', () => {
  it('without LEAVE_MANAGE / EVENT_APPROVE: no list is called', async () => {
    const leave = jest.spyOn(ApprovalsApi, 'pendingLeave');
    await render(<Approvals />);
    expect(screen.getByTestId('approvals-none')).toBeOnTheScreen();
    expect(leave).not.toHaveBeenCalled();
  });

  it('a manager approves a leave request with a comment; the row leaves the list', async () => {
    session.reset({ status: 'signedIn', me: { username: 'zz_mgr', permissions: ['LEAVE_MANAGE', 'LEAVE_VIEW'] } });
    jest.spyOn(ApprovalsApi, 'pendingLeave').mockResolvedValue(
      page([{ id: 'l1', employee: { fullName: 'ZZ Trần B' }, leaveType: { name: 'Phép năm' }, days: 2, startDate: '2026-12-10', endDate: '2026-12-11' }]),
    );
    const approve = jest.spyOn(ApprovalsApi, 'approveLeave').mockResolvedValue({ id: 'l1', status: 'APPROVED' });
    await render(<Approvals />);
    await fireEvent.changeText(await screen.findByTestId('ap-leave-l1-comment'), 'OK');
    await fireEvent.press(screen.getByTestId('ap-leave-l1-approve'));
    await waitFor(() => expect(screen.queryByTestId('ap-leave-l1')).toBeNull());
    expect(approve).toHaveBeenCalledWith('l1', 'OK');
    expect(screen.queryByTestId('ap-tab')).toBeNull(); // only one tab allowed → no switch
  });

  it('ATT_047 (not enough balance) stays with the message', async () => {
    session.reset({ status: 'signedIn', me: { username: 'zz_mgr', permissions: ['LEAVE_MANAGE'] } });
    jest.spyOn(ApprovalsApi, 'pendingLeave').mockResolvedValue(page([{ id: 'l2' }]));
    jest.spyOn(ApprovalsApi, 'approveLeave').mockRejectedValue(new ApiError(400, 'ATT_047', 'Không đủ số dư phép.'));
    await render(<Approvals />);
    await fireEvent.press(await screen.findByTestId('ap-leave-l2-approve'));
    expect(await screen.findByTestId('ap-leave-l2-error')).toHaveTextContent('Không đủ số dư phép.');
    expect(screen.getByTestId('ap-leave-l2')).toBeOnTheScreen();
  });
});
