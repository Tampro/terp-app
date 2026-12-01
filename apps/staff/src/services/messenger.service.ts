/**
 * Messenger (support-service MessengerController, MESSENGER_USE) + colleagues (iam ColleagueController, MESSENGER_USE).
 * One-to-one between active users of the same company; conversations are keyed by the OTHER user's IAM id; no names
 * in the messenger DTOs (they come from /iam/colleagues); no delete; no websocket (polling). Checked in terp-be 2026-12-01.
 * Errors: SUP_028 super admin / no company, SUP_029 not an active colleague, SUP_030 to yourself, SUP_031 empty message.
 */
import { withQuery, type IPage } from '@terp/core';

import { api } from '@/lib/api';

export interface Message {
  id?: string;
  fromUserId?: string;
  toUserId?: string;
  body?: string | null;
  attachmentFileId?: string | null;
  attachmentName?: string | null;
  mine?: boolean;
  seen?: boolean;
  seenAt?: string | null;
  createdDate?: string;
}

export interface Conversation {
  userId?: string;
  lastMessage?: Message | null;
  unreadCount?: number;
  favorite?: boolean;
  pinned?: boolean;
  /** last heartbeat under 2 minutes ago */
  online?: boolean;
  lastSeenAt?: string | null;
}

export interface Colleague {
  id?: string;
  username?: string;
  fullName?: string | null;
}

const enc = encodeURIComponent;
export const MESSAGE_MAX = 5000;

export const MessengerApi = {
  /** Latest first. */
  conversations: (page: number, size = 30) => api.request<IPage<Conversation>>(withQuery('/v1/messenger/conversations', { page, size })),
  /** Newest first, page / size only (no cursor). Reading does NOT mark as read. */
  messages: (userId: string, page: number, size = 30) =>
    api.request<IPage<Message>>(withQuery(`/v1/messenger/conversations/${enc(userId)}/messages`, { page, size })),
  send: (userId: string, body: string) =>
    api.request<Message>(`/v1/messenger/conversations/${enc(userId)}/messages`, { method: 'POST', body: { body } }),
  /** Marks every message from that user to me as read. */
  markRead: (userId: string) => api.request<{ marked?: number }>(`/v1/messenger/conversations/${enc(userId)}/read`, { method: 'POST' }),
  unreadCount: () => api.request<{ total?: number }>('/v1/messenger/unread-count'),
  /** Heartbeat: about every 60 s while a messenger screen is open. */
  presence: () => api.request<null>('/v1/messenger/presence', { method: 'PUT' }),
  pin: (userId: string, on: boolean) =>
    api.request<null>(`/v1/messenger/conversations/${enc(userId)}/pin`, { method: on ? 'PUT' : 'DELETE' }),
  favorite: (userId: string, on: boolean) => api.request<null>(`/v1/messenger/favorites/${enc(userId)}`, { method: on ? 'PUT' : 'DELETE' }),
};

export const ColleagueApi = {
  /** Active users of my company except me; keyword matches username or full name. */
  search: (keyword: string, page = 0, size = 20) =>
    api.request<IPage<Colleague>>(withQuery('/v1/iam/colleagues', { keyword: keyword.trim() || undefined, page, size })),
  /** 404 IAM_009 = not an active user of my company. */
  get: (id: string) => api.request<Colleague>(`/v1/iam/colleagues/${enc(id)}`),
};

/** Pinned first, then the backend order (latest activity). */
export function sortConversations(list: Conversation[]): Conversation[] {
  return [...list].sort((a, b) => Number(!!b.pinned) - Number(!!a.pinned));
}
