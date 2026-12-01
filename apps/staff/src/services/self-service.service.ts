/**
 * M2 staff self-service endpoints. Models mirror the backend DTOs (terp-be, checked 2026-12-01); every field optional.
 * Lists are ResponseListDto pages (page zero-based, default size 20).
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';

export interface Ref {
  id?: string;
  name?: string;
}

export interface EmployeeRef {
  id?: string;
  employeeNo?: string;
  fullName?: string;
  email?: string;
}

// ------------------------------------------------------------------ HR documents to acknowledge (document-service)

export type AckStatus = 'PENDING' | 'ACKNOWLEDGED' | 'EXEMPTED';

/** AckDto (AcknowledgmentService.java:68). `id` is the ACKNOWLEDGMENT id (download / acknowledge use it). */
export interface Acknowledgment {
  id?: string;
  document?: { id?: string; title?: string; description?: string | null };
  dueDate?: string | null;
  note?: string | null;
  status?: AckStatus;
  overdue?: boolean;
  assignedByName?: string | null;
  acknowledgedAt?: string | null;
  acknowledgeNote?: string | null;
  createdDate?: string;
}

/** isAuthenticated (no document permission). DOC_001 = not a company user. */
export const DocumentsApi = {
  my: (page: number) => api.request<IPage<Acknowledgment>>(withQuery('/v1/document/my-acknowledgments', { page, size: 20 })),
  /** DOC_014 = not pending. Body required: {} or {note ≤ 1000}. */
  acknowledge: (id: string, note?: string) =>
    api.request<Acknowledgment>(`/v1/document/my-acknowledgments/${encodeURIComponent(id)}/acknowledge`, {
      method: 'POST',
      body: note ? { note } : {},
    }),
  /** Only after acknowledging (DOC_026) and for an approved / published document (DOC_025). Signed, short-lived URL. */
  download: (id: string) =>
    api.request<{ url?: string }>(`/v1/document/my-acknowledgments/${encodeURIComponent(id)}/download`),
};

// ------------------------------------------------------------------ warnings + awards (employee-service lifecycle)

export type WarningStatus = 'PENDING' | 'APPROVED' | 'REJECTED';

export interface Warning {
  id?: string;
  warnedBy?: EmployeeRef;
  warningType?: Ref;
  severity?: Ref;
  subject?: string;
  warningDate?: string;
  description?: string | null;
  expiryDate?: string | null;
  expired?: boolean;
  status?: WarningStatus;
  acknowledgmentDate?: string | null;
  employeeResponse?: string | null;
}

export interface Award {
  id?: string;
  awardType?: Ref;
  awardDate?: string;
  gift?: string | null;
  description?: string | null;
}

/** EMP_041 = no employee profile (a note, not an error). */
export const LifecycleApi = {
  myWarnings: (page: number) => api.request<IPage<Warning>>(withQuery('/v1/lifecycle/warnings/my', { page, size: 20 })),
  /** Only while PENDING (EMP_097); replaces an earlier response; response 1..5000. */
  respond: (id: string, response: string) =>
    api.request<Warning>(`/v1/lifecycle/warnings/my/${encodeURIComponent(id)}/response`, { method: 'PUT', body: { response } }),
  myAwards: (page: number) => api.request<IPage<Award>>(withQuery('/v1/lifecycle/awards/my', { page, size: 20 })),
};

// ------------------------------------------------------------------ calendar (report-service) + my interviews

export type CalendarKind =
  | 'MEETING'
  | 'HOLIDAY'
  | 'LEAVE'
  | 'BIRTHDAY'
  | 'SALES_INVOICE'
  | 'PURCHASE_INVOICE'
  | 'EVENT'
  | 'DEAL_TASK'
  | 'LEAD_TASK'
  | 'CONTRACT_END'
  | 'PROJECT_TASK'
  | 'ZOOM_MEETING'
  | 'INTERVIEW';

export interface CalendarEvent {
  kind?: CalendarKind;
  id?: string;
  title?: string;
  start?: string;
  end?: string | null;
  startTime?: string | null;
  endTime?: string | null;
  allDay?: boolean;
  status?: string | null;
}

export interface CalendarView {
  from?: string;
  to?: string;
  today?: string;
  events?: CalendarEvent[];
  upcoming?: CalendarEvent[];
  /** kinds the caller may not read (COMMON_004…): left out, not an error */
  unavailable?: Partial<Record<CalendarKind, string>>;
}

export const CALENDAR_MAX_DAYS = 62; // REP_001

export type InterviewStatus = 'SCHEDULED' | 'COMPLETED' | 'CANCELLED' | 'NO_SHOW';

export interface Interview {
  id?: string;
  candidate?: { id?: string; fullName?: string; jobTitle?: string };
  round?: Ref;
  interviewType?: Ref;
  date?: string;
  startTime?: string;
  durationMinutes?: number;
  location?: string | null;
  meetingLink?: string | null;
  status?: InterviewStatus;
  feedbackSubmitted?: boolean;
}

export const CalendarApi = {
  /** from / to inclusive ISO dates, at most 62 days (REP_001). */
  range: (from: string, to: string) => api.request<CalendarView>(withQuery('/v1/reports/calendar', { from, to })),
  /** Interviews where I am on the panel, from today. No employee profile: the real backend answers EMP_001 (seen
   *  2026-12-01 with a seeded employee account), the code says REC_069: both are shown as a note. */
  myInterviews: (page: number) => api.request<IPage<Interview>>(withQuery('/v1/recruitment/interviews/my', { page, size: 20 })),
};

// ------------------------------------------------------------------ approvals (managers only)

export interface LeaveApplication {
  id?: string;
  employee?: EmployeeRef & { designation?: string | null };
  leaveType?: { id?: string; name?: string; color?: string };
  startDate?: string;
  endDate?: string;
  days?: number;
  reason?: string | null;
  status?: 'PENDING' | 'APPROVED' | 'REJECTED';
  appliedOn?: string;
}

export interface CompanyEvent {
  id?: string;
  title?: string;
  eventType?: Ref;
  startDate?: string;
  endDate?: string | null;
  startTime?: string | null;
  endTime?: string | null;
  location?: string | null;
  description?: string | null;
  status?: 'PENDING' | 'APPROVED' | 'REJECTED';
}

/**
 * Leave: list LEAVE_VIEW, decide LEAVE_MANAGE (no separate approve permission); ATT_020 already decided,
 * ATT_047 not enough balance. Events (meeting-service): list EVENT_VIEW, decide EVENT_APPROVE, no body; MTG_019 not pending.
 */
export const ApprovalsApi = {
  pendingLeave: (page: number) =>
    api.request<IPage<LeaveApplication>>(withQuery('/v1/attendance/leave/applications', { status: 'PENDING', page, size: 20 })),
  approveLeave: (id: string, comments?: string) =>
    api.request<LeaveApplication>(`/v1/attendance/leave/applications/${encodeURIComponent(id)}/approve`, {
      method: 'PUT',
      body: comments ? { comments } : {},
    }),
  rejectLeave: (id: string, comments?: string) =>
    api.request<LeaveApplication>(`/v1/attendance/leave/applications/${encodeURIComponent(id)}/reject`, {
      method: 'PUT',
      body: comments ? { comments } : {},
    }),
  pendingEvents: (page: number) =>
    api.request<IPage<CompanyEvent>>(withQuery('/v1/meeting/events', { status: 'PENDING', page, size: 20 })),
  approveEvent: (id: string) => api.request<CompanyEvent>(`/v1/meeting/events/${encodeURIComponent(id)}/approve`, { method: 'PUT' }),
  rejectEvent: (id: string) => api.request<CompanyEvent>(`/v1/meeting/events/${encodeURIComponent(id)}/reject`, { method: 'PUT' }),
};
