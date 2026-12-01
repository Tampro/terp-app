/**
 * Staff self-service endpoints used by M1. Models mirror the backend DTOs (terp-be, checked 2026-12-01); every field is
 * optional and screens stay null-safe. Ids are strings on the wire. Times: LocalDate "2026-12-01", LocalTime "08:30:00"
 * (company time), Instant ISO-8601 UTC.
 */
import { withQuery, type IPage, type Tokens } from '@terp/core';

import { api } from '@/lib/api';

// ------------------------------------------------------------------ auth (iam AuthController / AuthForms)

export const AuthFlowApi = {
  /** After AUTH_004 on login: the temporary password is replaced, tokens come back. AUTH_007 = password policy. */
  async initialPassword(username: string, currentPassword: string, newPassword: string) {
    const tokens = await api.request<Tokens>('/v1/auth/initial-password', {
      method: 'POST',
      body: { username, currentPassword, newPassword },
      auth: false,
    });
    await api.storage.set(tokens);
    return tokens;
  },
  /** Always 200 (no account enumeration); the e-mail holds a link valid 30 min. AUTH_013 = rate limit. */
  forgotPassword: (email: string) =>
    api.request<null>('/v1/auth/forgot-password', { method: 'POST', body: { email }, auth: false }),
};

// ------------------------------------------------------------------ me (iam MeController / ProfileService)

export interface Profile {
  username?: string;
  fullName?: string;
  email?: string;
  mobile?: string | null;
  avatarFileId?: string | null;
  avatarUrl?: string | null;
  superAdmin?: boolean;
}

/** PUT is a full replacement: avatarFileId must be sent back or the avatar is removed. */
export interface ProfileForm {
  fullName: string;
  email: string;
  mobile?: string | null;
  avatarFileId?: string | null;
}

export const MeApi = {
  profile: () => api.request<Profile>('/v1/me/profile'),
  saveProfile: (form: ProfileForm) => api.request<Profile>('/v1/me/profile', { method: 'PUT', body: form }),
  /** Ends EVERY session (this one too): the caller signs out locally afterwards. AUTH_017 = current password wrong. */
  changePassword: (currentPassword: string, newPassword: string, confirmPassword: string) =>
    api.request<null>('/v1/me/password', { method: 'PUT', body: { currentPassword, newPassword, confirmPassword } }),
};

// ------------------------------------------------------------------ attendance (ClockController, MyLeaveController)

export interface Shift {
  id?: string;
  name?: string;
  startTime?: string;
  endTime?: string;
  gracePeriodMinutes?: number;
  nightShift?: boolean;
}

export type RecordStatus = 'PRESENT' | 'ABSENT' | 'HALF_DAY' | 'ON_LEAVE' | 'HOLIDAY';

export interface AttendanceRecord {
  id?: string;
  date?: string;
  clockIn?: string | null;
  clockOut?: string | null;
  status?: RecordStatus;
  late?: boolean;
  earlyDeparture?: boolean;
  totalHours?: number | string | null;
  overtimeHours?: number | string | null;
  notes?: string | null;
  autoClockedOut?: boolean;
}

export interface Today {
  date?: string;
  record?: AttendanceRecord | null;
  shift?: Shift | null;
  canClockIn?: boolean;
  canClockOut?: boolean;
}

export interface LeaveTypeRef {
  id?: string;
  name?: string;
  color?: string;
}

export interface BalanceLine {
  leaveType?: LeaveTypeRef;
  allocated?: number | string;
  carriedForward?: number | string;
  adjustment?: number | string;
  total?: number | string;
  used?: number | string;
  available?: number | string;
}

export type LeaveStatus = 'PENDING' | 'APPROVED' | 'REJECTED';

export interface MyApplication {
  id?: string;
  leaveType?: LeaveTypeRef;
  startDate?: string;
  endDate?: string;
  totalDays?: number;
  status?: LeaveStatus;
  createdDate?: string;
}

export interface MyLeave {
  year?: number;
  balances?: BalanceLine[];
  pendingApplications?: number;
  recentApplications?: MyApplication[];
}

/**
 * ATTENDANCE_SELF. Errors to show as a note, not as a failure: ATT_060 / EMP_001 (no employee profile), ATT_004 (super
 * admin). ATT_054 = IP restriction (mobile networks are blocked when it is on), ATT_055 already clocked in, ATT_056 no
 * open clock-in.
 */
export const AttendanceApi = {
  today: () => api.request<Today>('/v1/attendance/me/today'),
  clockIn: (notes?: string) =>
    api.request<AttendanceRecord>('/v1/attendance/me/clock-in', { method: 'POST', body: notes ? { notes } : {} }),
  clockOut: (notes?: string) =>
    api.request<AttendanceRecord>('/v1/attendance/me/clock-out', { method: 'POST', body: notes ? { notes } : {} }),
  myLeave: () => api.request<MyLeave>('/v1/attendance/me/leave'),
};

/** Codes meaning "this account has no employee profile / is not an employee": a note, not an error. */
export const NO_EMPLOYEE_CODES = ['ATT_060', 'EMP_001', 'ATT_004'];

// ------------------------------------------------------------------ my dashboard (report-service)

export interface DashboardPart<T = unknown> {
  data?: T | null;
  /** COMMON_004 = no permission, NOT_AVAILABLE, or the owning service's code */
  error?: string | null;
}

export interface MyProfileCard {
  employeeId?: string;
  employeeNo?: string;
  fullName?: string;
  profileImageUrl?: string | null;
  branch?: string | null;
  department?: string | null;
  designation?: string | null;
}

/** AnnouncementDto (employee-service AnnouncementDtos.java:39), only the fields the app shows. */
export interface AnnouncementRow {
  id?: string;
  title?: string;
  shortDescription?: string | null;
  startDate?: string;
  endDate?: string | null;
  highPriority?: boolean;
  featured?: boolean;
}

export interface MyDashboard {
  today?: string;
  parts?: {
    myProfile?: DashboardPart<MyProfileCard>;
    myShift?: DashboardPart<Shift>;
    /** report-service rows(): the `content` of /org/announcements/my (latest 5) as a plain list */
    myAnnouncements?: DashboardPart<AnnouncementRow[]>;
    [key: string]: DashboardPart | undefined;
  };
  unavailable?: Record<string, string>;
}

export const DashboardApi = {
  my: () => api.request<MyDashboard>('/v1/reports/my-dashboard'),
};

/** A failed or missing part (no permission, no employee profile, service down) gives an empty list. */
export function announcementRows(part?: DashboardPart<AnnouncementRow[]>): AnnouncementRow[] {
  return Array.isArray(part?.data) ? part.data : [];
}

// ------------------------------------------------------------------ notifications (FeedController)

export interface FeedItem {
  id?: string;
  eventType?: string;
  title?: string;
  linkType?: string | null;
  linkId?: string | null;
  read?: boolean;
  readAt?: string | null;
  createdAt?: string;
}

/** Any signed-in company user. NTF_007 = not a user of a company (super admin). */
export const FeedApi = {
  list: (page: number, unreadOnly: boolean, size = 20) =>
    api.request<IPage<FeedItem>>(withQuery('/v1/notifications/me', { page, size, unreadOnly: unreadOnly || undefined })),
  unreadCount: () => api.request<{ count?: number }>('/v1/notifications/me/unread-count'),
  read: (id: string) => api.request<FeedItem>(`/v1/notifications/me/${encodeURIComponent(id)}/read`, { method: 'POST' }),
  readAll: () => api.request<{ marked?: number }>('/v1/notifications/me/read-all', { method: 'POST' }),
};

// ------------------------------------------------------------------ company settings (iam)

export interface EffectiveSettings {
  system?: {
    defaultLanguage?: string;
    dateFormat?: string;
    timeFormat?: string;
    defaultTimezone?: string;
  };
  brand?: {
    titleText?: string | null;
    themeColor?: string | null;
    themeMode?: 'LIGHT' | 'DARK' | 'SYSTEM' | null;
    logoLightUrl?: string | null;
    logoDarkUrl?: string | null;
  };
}

export const CompanySettingsApi = {
  /** Super admin without companyId → IAM_003: only called for company users. */
  effective: () => api.request<EffectiveSettings>('/v1/settings/company/effective'),
};
