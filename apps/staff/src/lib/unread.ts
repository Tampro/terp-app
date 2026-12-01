import { useEffect, useSyncExternalStore } from 'react';
import { AppState } from 'react-native';

import { FeedApi } from '@/services/staff.service';

import { session } from './session';

/**
 * Unread notification count for the Inbox tab badge. Polled every 60 s while the app is in the foreground and refreshed
 * when it comes back (no push yet: G-01/02). The inbox screen calls `unread.refresh()` after marking items read.
 */
let count = 0;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((fn) => fn());

export const unread = {
  get: () => count,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  async refresh() {
    try {
      count = (await FeedApi.unreadCount())?.count ?? 0;
    } catch {
      return; // keep the last value: a badge is not worth an error
    }
    emit();
  },
  set(n: number) {
    count = Math.max(0, n);
    emit();
  },
};

session.onSignOut(() => unread.set(0));

/** Mount once inside the signed-in area: starts / stops the polling with the screen and the app state. */
export function useUnreadPolling(intervalMs = 60_000) {
  useEffect(() => {
    unread.refresh();
    let timer: ReturnType<typeof setInterval> | undefined = setInterval(() => unread.refresh(), intervalMs);
    const sub = AppState.addEventListener('change', (s) => {
      if (s === 'active') {
        unread.refresh();
        timer ??= setInterval(() => unread.refresh(), intervalMs);
      } else if (timer) {
        clearInterval(timer);
        timer = undefined;
      }
    });
    return () => {
      sub.remove();
      if (timer) clearInterval(timer);
    };
  }, [intervalMs]);
}

export function useUnreadCount() {
  return useSyncExternalStore(unread.subscribe, unread.get, unread.get);
}
