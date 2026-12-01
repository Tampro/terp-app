import { createContext, useContext, useMemo, type ReactNode } from 'react';
import { useColorScheme } from 'react-native';

import { brandColor, brandMode, makeTheme, resolveMode, type ModePreference, type Theme } from './theme';

/** Brand block of GET /v1/settings/public (or /settings/company/effective): only the fields the app uses. */
export interface BrandInput {
  themeColor?: string | null;
  themeMode?: string | null;
}

const ThemeContext = createContext<Theme>(makeTheme('light'));

/**
 * Brand = defaults; the user's own pick (`mode`) wins, as on the web. Without a brand: platform blue + device scheme.
 */
export function ThemeProvider({
  brand,
  mode,
  children,
}: {
  brand?: BrandInput | null;
  mode?: ModePreference;
  children: ReactNode;
}) {
  const system = useColorScheme();
  const resolved = resolveMode(system, mode, brandMode(brand?.themeMode));
  const primary = brandColor(brand?.themeColor);
  const theme = useMemo(() => makeTheme(resolved, primary), [resolved, primary]);
  return <ThemeContext.Provider value={theme}>{children}</ThemeContext.Provider>;
}

export const useTheme = () => useContext(ThemeContext);
