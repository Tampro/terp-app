import { useSyncExternalStore } from 'react';

import { CompanySettingsApi, type EffectiveSettings } from '@/services/staff.service';

import { session } from './session';

/**
 * Effective settings of the signed-in user's company: brand (theme colour / mode) and system (time zone, formats).
 * Loaded after sign-in, cleared on sign-out (rule #2). A failure keeps the platform brand and the device zone.
 */
let settings: EffectiveSettings | null = null;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((fn) => fn());

export const company = {
  get: () => settings,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  async load() {
    try {
      settings = await CompanySettingsApi.effective();
    } catch {
      settings = null;
    }
    emit();
  },
  clear() {
    settings = null;
    emit();
  },
};

session.onSignOut(() => company.clear());

export function useCompany() {
  return useSyncExternalStore(company.subscribe, company.get, company.get);
}

/** IANA zone of the company, or undefined (= device zone) while unknown. */
export function useCompanyTimeZone() {
  return useCompany()?.system?.defaultTimezone ?? undefined;
}
