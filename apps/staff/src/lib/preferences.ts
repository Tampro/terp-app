import type { ModePreference } from '@terp/ui';
import * as SecureStore from 'expo-secure-store';
import { useSyncExternalStore } from 'react';
import { Platform } from 'react-native';

/**
 * Per-device preferences that are not secrets: the user's light / dark / system pick (the brand gives the default;
 * the user's pick wins, as on the web). Kept in SecureStore only because it is already there (no AsyncStorage).
 */
const KEY = 'erp.staff.themeMode';
const MODES: ModePreference[] = ['system', 'light', 'dark'];

let themeMode: ModePreference | undefined;
const listeners = new Set<() => void>();

const isMode = (v: unknown): v is ModePreference => typeof v === 'string' && (MODES as string[]).includes(v);

export const preferences = {
  MODES,
  getThemeMode: () => themeMode,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  async init() {
    if (Platform.OS === 'web') return;
    const saved = await SecureStore.getItemAsync(KEY).catch(() => null);
    if (isMode(saved)) {
      themeMode = saved;
      listeners.forEach((fn) => fn());
    }
  },
  /** 'system' is stored too: it means "follow the phone", not "use the brand default". */
  async setThemeMode(mode: ModePreference) {
    themeMode = mode;
    listeners.forEach((fn) => fn());
    if (Platform.OS !== 'web') await SecureStore.setItemAsync(KEY, mode).catch(() => {});
  },
  /** Tests only. */
  reset() {
    themeMode = undefined;
    listeners.forEach((fn) => fn());
  },
};

export function useThemeMode() {
  return useSyncExternalStore(preferences.subscribe, preferences.getThemeMode, preferences.getThemeMode);
}
