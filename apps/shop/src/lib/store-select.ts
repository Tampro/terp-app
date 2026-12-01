import * as SecureStore from 'expo-secure-store';
import { useSyncExternalStore } from 'react';
import { Platform } from 'react-native';

/**
 * The store the customer shops from (price and "sold out" are per store). Chosen from the phone's location
 * (/public/shop/{slug}/resolve) or from a saved address's serving store. Kept on the device (not a secret, but SecureStore
 * is the only store the app has).
 */
export interface SelectedStore {
  id: string;
  name?: string;
  orderableNow?: boolean;
  opensAt?: string | null;
  /** how it was chosen */
  source: 'location' | 'address';
}

const KEY = 'erp.shop.store';
let current: SelectedStore | null = null;
let loaded = false;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((fn) => fn());

export const storeSelect = {
  get: () => current,
  isLoaded: () => loaded,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  async init() {
    try {
      if (Platform.OS !== 'web') {
        const raw = await SecureStore.getItemAsync(KEY);
        current = raw ? (JSON.parse(raw) as SelectedStore) : null;
      }
    } catch {
      current = null;
    }
    loaded = true;
    emit();
  },
  async set(s: SelectedStore | null) {
    current = s;
    emit();
    if (Platform.OS === 'web') return;
    if (s) await SecureStore.setItemAsync(KEY, JSON.stringify(s)).catch(() => {});
    else await SecureStore.deleteItemAsync(KEY).catch(() => {});
  },
  /** Tests only. */
  reset(s: SelectedStore | null = null) {
    current = s;
    loaded = true;
    emit();
  },
};

export function useSelectedStore() {
  return useSyncExternalStore(storeSelect.subscribe, storeSelect.get, storeSelect.get);
}
