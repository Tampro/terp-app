import { useEffect, useSyncExternalStore } from 'react';

import { ColleagueApi, type Colleague } from '@/services/messenger.service';

import { session } from './session';

/**
 * Names of colleagues by IAM user id (the messenger DTOs carry ids only). One request per unknown id, shared by every
 * screen; cleared on sign-out (rule #2). An id that is no longer an active colleague (IAM_009) is remembered as unknown.
 */
const cache = new Map<string, Colleague | null>();
const inflight = new Set<string>();
const listeners = new Set<() => void>();
let version = 0;
const emit = () => {
  version++;
  listeners.forEach((fn) => fn());
};

export const colleagues = {
  get: (id: string) => cache.get(id),
  put(list: Colleague[]) {
    for (const c of list) if (c.id) cache.set(c.id, c);
    emit();
  },
  async ensure(ids: (string | undefined)[]) {
    const missing = ids.filter((id): id is string => !!id && !cache.has(id) && !inflight.has(id));
    await Promise.all(
      missing.map(async (id) => {
        inflight.add(id);
        try {
          cache.set(id, await ColleagueApi.get(id));
        } catch {
          cache.set(id, null);
        } finally {
          inflight.delete(id);
        }
      }),
    );
    if (missing.length) emit();
  },
  clear() {
    cache.clear();
    emit();
  },
};

session.onSignOut(() => colleagues.clear());

/** Display name for an id: full name, else username, else a short id. Loads unknown ids in the background. */
export function useColleagueName(id?: string): string {
  useSyncExternalStore(
    (fn) => {
      listeners.add(fn);
      return () => listeners.delete(fn);
    },
    () => version,
  );
  useEffect(() => {
    if (id && !cache.has(id)) void colleagues.ensure([id]);
  }, [id]);
  const c = id ? cache.get(id) : undefined;
  return c?.fullName || c?.username || (id ? `#${id}` : '-');
}
