import { useSyncExternalStore } from 'react';

import en, { type AppKey } from './locales/en';
import ko from './locales/ko';
import vi from './locales/vi';
import { WEB_TEXTS, type WebKey } from './web.generated';

/** Same model as terp-web lib/i18n.ts: vi / en / ko ship with the app, a missing text falls back to English, then the key. */
export const LANGUAGES = ['vi', 'en', 'ko'] as const;
export type Language = (typeof LANGUAGES)[number];
export type TranslationKey = AppKey | WebKey;
export type Params = Record<string, string | number>;

const APP: Record<Language, Partial<Record<AppKey, string>>> = { en, vi, ko };

export const isLanguage = (v: unknown): v is Language => typeof v === 'string' && (LANGUAGES as readonly string[]).includes(v);

export function translate(language: Language, key: TranslationKey, params?: Params): string {
  const app = APP[language] as Record<string, string | undefined>;
  const web = WEB_TEXTS[language] as Record<string, string | undefined>;
  let text =
    app[key] ?? web[key] ?? (en as Record<string, string | undefined>)[key] ?? (WEB_TEXTS.en as Record<string, string>)[key] ?? key;
  for (const [k, v] of Object.entries(params ?? {})) text = text.split(`{${k}}`).join(String(v));
  return text;
}

/** Device locale ("ko-KR", "vi") → a supported language; otherwise vi (the web default). */
export function pickLanguage(locale?: string | null): Language {
  const base = (locale ?? '').toLowerCase().split(/[-_]/)[0];
  return isLanguage(base) ? base : 'vi';
}

export function deviceLocale(): string | undefined {
  try {
    return Intl.DateTimeFormat().resolvedOptions().locale;
  } catch {
    return undefined;
  }
}

/** Where the chosen language is kept (SecureStore in the apps, memory in tests). */
export interface LanguageStorage {
  get(): Promise<string | null>;
  set(value: string): Promise<void>;
}

// ------------------------------------------------------------ store (no extra library; useSyncExternalStore)

let current: Language = pickLanguage(deviceLocale());
let storage: LanguageStorage | undefined;
const listeners = new Set<() => void>();

export const languageStore = {
  get: () => current,
  subscribe(fn: () => void) {
    listeners.add(fn);
    return () => listeners.delete(fn);
  },
  /** Changes the language, re-renders every useT() and saves the pick. */
  async set(lang: Language) {
    if (lang === current) return;
    current = lang;
    listeners.forEach((fn) => fn());
    await storage?.set(lang);
  },
  /** Called once at start-up: restores the saved pick (if any) and remembers where to save later picks. */
  async init(s: LanguageStorage) {
    storage = s;
    const saved = await s.get().catch(() => null);
    if (isLanguage(saved) && saved !== current) {
      current = saved;
      listeners.forEach((fn) => fn());
    }
  },
  /** Tests only. */
  reset(lang: Language = 'vi') {
    current = lang;
    storage = undefined;
    listeners.forEach((fn) => fn());
  },
};

export function useLanguage(): Language {
  return useSyncExternalStore(languageStore.subscribe, languageStore.get, languageStore.get);
}

export function useT() {
  const lang = useLanguage();
  return (key: TranslationKey, params?: Params) => translate(lang, key, params);
}
