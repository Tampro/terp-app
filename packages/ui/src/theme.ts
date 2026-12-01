/** Design tokens + light / dark palettes. The brand only changes `primary` (same rule as the web brand-applier). */

export type ColorMode = 'light' | 'dark';
export type ModePreference = ColorMode | 'system';

export interface Palette {
  background: string;
  surface: string;
  surfaceMuted: string;
  border: string;
  text: string;
  textMuted: string;
  primary: string;
  onPrimary: string;
  danger: string;
  onDanger: string;
  success: string;
  warning: string;
  /** Overlay behind sheets / dialogs. */
  backdrop: string;
}

export const spacing = { xs: 4, sm: 8, md: 12, lg: 16, xl: 24, xxl: 32 } as const;
export const radius = { sm: 6, md: 10, lg: 16, pill: 999 } as const;
export const fontSize = { xs: 12, sm: 14, md: 16, lg: 18, xl: 22, xxl: 28 } as const;
/** Minimum touch target (Android 48dp / iOS 44pt): the larger one. */
export const touchTarget = 48;

/** Default brand: the platform's blue (web BRAND_COLORS.blue). */
export const DEFAULT_PRIMARY = '#3b82f6';

/** Named brand colours of the web Brand settings (`themeColor`), terp-web store/brand.store.ts. */
export const BRAND_COLORS: Record<string, string> = {
  blue: '#3b82f6',
  green: '#10b981',
  purple: '#8b5cf6',
  orange: '#f97316',
  red: '#ef4444',
  teal: '#14b8a6',
};

/** `themeColor` is a name or #rrggbb; anything else = no brand colour. */
export function brandColor(v?: string | null): string | undefined {
  if (!v) return undefined;
  if (/^#[0-9a-fA-F]{6}$/.test(v)) return v;
  return BRAND_COLORS[v];
}

/** Brand `themeMode` LIGHT / DARK / SYSTEM → preference (undefined = not set). */
export function brandMode(themeMode?: string | null): ModePreference | undefined {
  return themeMode === 'DARK' ? 'dark' : themeMode === 'LIGHT' ? 'light' : themeMode === 'SYSTEM' ? 'system' : undefined;
}

/** User pick wins over the brand default; 'system' follows the device. */
export function resolveMode(
  system: ColorMode | null | undefined,
  user?: ModePreference,
  brand?: ModePreference,
): ColorMode {
  const pref = user ?? brand ?? 'system';
  if (pref === 'system') return system === 'dark' ? 'dark' : 'light';
  return pref;
}

/** Relative luminance (WCAG) of #rrggbb. */
export function luminance(hex: string): number {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const c = parseInt(hex.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** Text colour on a filled background: white unless the colour is light (contrast ≥ 4.5 is not guaranteed for mid tones). */
export const onColor = (hex: string) => (luminance(hex) > 0.4 ? '#111827' : '#ffffff');

const light: Omit<Palette, 'primary' | 'onPrimary'> = {
  background: '#f5f6f8',
  surface: '#ffffff',
  surfaceMuted: '#eef0f3',
  border: '#d6dae1',
  text: '#111827',
  textMuted: '#6b7280',
  danger: '#dc2626',
  onDanger: '#ffffff',
  success: '#059669',
  warning: '#d97706',
  backdrop: 'rgba(0,0,0,0.4)',
};

const dark: Omit<Palette, 'primary' | 'onPrimary'> = {
  background: '#0b0f17',
  surface: '#151b26',
  surfaceMuted: '#1e2633',
  border: '#2c3545',
  text: '#f3f4f6',
  textMuted: '#9ca3af',
  danger: '#f87171',
  onDanger: '#111827',
  success: '#34d399',
  warning: '#fbbf24',
  backdrop: 'rgba(0,0,0,0.6)',
};

export interface Theme {
  mode: ColorMode;
  colors: Palette;
  spacing: typeof spacing;
  radius: typeof radius;
  fontSize: typeof fontSize;
}

export function makeTheme(mode: ColorMode, primary: string = DEFAULT_PRIMARY): Theme {
  const base = mode === 'dark' ? dark : light;
  return { mode, colors: { ...base, primary, onPrimary: onColor(primary) }, spacing, radius, fontSize };
}
