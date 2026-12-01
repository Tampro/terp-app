import * as SecureStore from 'expo-secure-store';
import { useSyncExternalStore } from 'react';
import { Platform } from 'react-native';

/**
 * C-22 recently viewed items, newest first, kept on the device only (never sent to the backend). SecureStore is the only
 * store the app has and warns above ~2 KB per value, so only {id, name} of the last MAX items are kept (names cut).
 * Item ids are inventory ids, the same at every store: opening one shows the selected store's price.
 */
export interface RecentItem {
  id: string;
  name: string;
}

export const RECENT_MAX = 10;
const NAME_MAX = 40;
const KEY = 'erp.shop.recent';
const EMPTY: RecentItem[] = [];
let items: RecentItem[] = EMPTY;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((fn) => fn());

function save() {
  if (Platform.OS === 'web') return;
  void Promise.resolve()
    .then(() => SecureStore.setItemAsync(KEY, JSON.stringify(items)))
    .catch(() => {});
}

/** Pure: put `item` first, drop its older copy, keep at most RECENT_MAX. */
export function pushRecent(list: RecentItem[], item: RecentItem): RecentItem[] {
  const entry = { id: item.id, name: item.name.slice(0, NAME_MAX) };
  return [entry, ...list.filter((x) => x.id !== item.id)].slice(0, RECENT_MAX);
}

export const recent = {
  get: () => items,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  async init() {
    try {
      if (Platform.OS !== 'web') {
        const raw = await SecureStore.getItemAsync(KEY);
        const parsed = raw ? (JSON.parse(raw) as RecentItem[]) : [];
        items = Array.isArray(parsed) ? parsed.filter((x) => x && typeof x.id === 'string' && typeof x.name === 'string') : [];
      }
    } catch {
      items = EMPTY;
    }
    emit();
  },
  add(item: RecentItem) {
    if (items[0]?.id === item.id && items[0]?.name === item.name.slice(0, NAME_MAX)) return;
    items = pushRecent(items, item);
    emit();
    save();
  },
  clear() {
    items = EMPTY;
    emit();
    if (Platform.OS !== 'web')
      void Promise.resolve()
        .then(() => SecureStore.deleteItemAsync(KEY))
        .catch(() => {});
  },
  /** Tests only. */
  reset(list: RecentItem[] = EMPTY) {
    items = list;
    emit();
  },
};

export function useRecent() {
  return useSyncExternalStore(recent.subscribe, recent.get, recent.get);
}
