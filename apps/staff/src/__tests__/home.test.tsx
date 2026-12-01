import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';

import Home from '@/app/(tabs)/index';
import { ClockCard } from '@/components/clock-card';
import { LeaveCard } from '@/components/leave-card';
import { session } from '@/lib/session';
import { AttendanceApi, DashboardApi } from '@/services/staff.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));

beforeEach(() => {
  jest.restoreAllMocks();
  languageStore.reset('vi');
  session.reset({ status: 'signedIn', me: { username: 'zz_user' } });
});

describe('ClockCard', () => {
  it('before clocking in: shift + "Clock in"; success shows the time and reloads', async () => {
    const onChanged = jest.fn();
    jest.spyOn(AttendanceApi, 'clockIn').mockResolvedValue({ clockIn: '08:02:11' });
    await render(
      <ClockCard
        today={{ canClockIn: true, canClockOut: false, shift: { name: 'Hành chính', startTime: '08:00:00', endTime: '17:00:00' } }}
        onChanged={onChanged}
      />,
    );
    expect(screen.getByTestId('clock-shift')).toHaveTextContent('Ca Hành chính: 08:00 – 17:00');
    await fireEvent.press(screen.getByTestId('clock-in'));
    expect(await screen.findByTestId('clock-done-msg')).toHaveTextContent('Đã chấm công vào lúc 08:02');
    expect(onChanged).toHaveBeenCalled();
  });

  it('after clocking in: shows the time, the late flag and "Clock out"', async () => {
    await render(
      <ClockCard
        today={{ canClockIn: false, canClockOut: true, record: { clockIn: '08:20:00', late: true } }}
        onChanged={jest.fn()}
      />,
    );
    expect(screen.getByTestId('clock-in-at')).toHaveTextContent('Vào 08:20');
    expect(screen.getByText('Đi muộn')).toBeOnTheScreen();
    expect(screen.getByTestId('clock-out')).toBeOnTheScreen();
  });

  it('ATT_054 (IP restriction) shows the backend message and the Wi-Fi explanation', async () => {
    jest.spyOn(AttendanceApi, 'clockIn').mockRejectedValue(new ApiError(403, 'ATT_054', 'Không được chấm công từ địa chỉ IP này.'));
    await render(<ClockCard today={{ canClockIn: true }} onChanged={jest.fn()} />);
    await fireEvent.press(screen.getByTestId('clock-in'));
    expect(await screen.findByTestId('clock-error')).toHaveTextContent('Không được chấm công từ địa chỉ IP này.');
    expect(screen.getByText(/Wi-Fi văn phòng/)).toBeOnTheScreen();
  });

  it('both done: no button, "done for today"', async () => {
    await render(<ClockCard today={{ canClockIn: false, canClockOut: false, record: { clockIn: '08:00:00', clockOut: '17:05:00' } }} onChanged={jest.fn()} />);
    expect(screen.getByTestId('clock-finished')).toBeOnTheScreen();
    expect(screen.queryByTestId('clock-in')).toBeNull();
    expect(screen.queryByTestId('clock-out')).toBeNull();
  });
});

describe('LeaveCard', () => {
  it('balances (BigDecimal as number or string), pending count, recent requests with status', async () => {
    await render(
      <LeaveCard
        leave={{
          year: 2026,
          balances: [{ leaveType: { id: '1', name: 'Phép năm' }, available: '7.50', total: 12 }],
          pendingApplications: 1,
          recentApplications: [
            { id: '9', leaveType: { name: 'Phép năm' }, startDate: '2026-12-03', endDate: '2026-12-04', totalDays: 2, status: 'PENDING' },
          ],
        }}
      />,
    );
    expect(screen.getByText('Nghỉ phép 2026')).toBeOnTheScreen();
    expect(screen.getByTestId('leave-balance-1')).toHaveTextContent('Còn 7.5 / 12 ngày');
    expect(screen.getByTestId('leave-pending')).toHaveTextContent('1 đơn đang chờ duyệt');
    expect(screen.getByText('Chờ duyệt')).toBeOnTheScreen();
  });
});

describe('Home', () => {
  it('no employee profile (ATT_060) → one note instead of the clock and leave cards; dashboard still shown', async () => {
    jest.spyOn(DashboardApi, 'my').mockResolvedValue({
      parts: { myAnnouncements: { data: [{ id: 'a1', title: 'ZZ Họp toàn công ty', startDate: '2026-12-01' }] } },
    });
    jest.spyOn(AttendanceApi, 'today').mockRejectedValue(new ApiError(404, 'ATT_060', 'no profile'));
    jest.spyOn(AttendanceApi, 'myLeave').mockRejectedValue(new ApiError(404, 'ATT_060', 'no profile'));
    await render(<Home />);
    expect(await screen.findByTestId('home-no-profile')).toBeOnTheScreen();
    expect(screen.queryByTestId('clock-card')).toBeNull();
    expect(screen.getByText('ZZ Họp toàn công ty')).toBeOnTheScreen();
    expect(screen.getByTestId('home-name')).toHaveTextContent('Xin chào, zz_user');
  });

  it('a failing dashboard does not hide the clock card', async () => {
    jest.spyOn(DashboardApi, 'my').mockRejectedValue(new ApiError(503, 'COMMON_002', 'down'));
    jest.spyOn(AttendanceApi, 'today').mockResolvedValue({ canClockIn: true });
    jest.spyOn(AttendanceApi, 'myLeave').mockResolvedValue({ year: 2026, balances: [] });
    await render(<Home />);
    expect(await screen.findByTestId('clock-in')).toBeOnTheScreen();
    expect(screen.getByTestId('leave-card')).toBeOnTheScreen();
    expect(screen.getByText('Không có thông báo nội bộ')).toBeOnTheScreen();
  });

  it('employee name from the dashboard profile part', async () => {
    jest.spyOn(DashboardApi, 'my').mockResolvedValue({ parts: { myProfile: { data: { fullName: 'ZZ Nguyễn Văn A' } } } });
    jest.spyOn(AttendanceApi, 'today').mockResolvedValue({});
    jest.spyOn(AttendanceApi, 'myLeave').mockResolvedValue({});
    await render(<Home />);
    await waitFor(() => expect(screen.getByTestId('home-name')).toHaveTextContent('Xin chào, ZZ Nguyễn Văn A'));
  });
});
