import { languageStore, useT } from '@terp/i18n';
import { ThemeProvider as UiThemeProvider, useTheme, type BrandInput } from '@terp/ui';
import { DarkTheme, DefaultTheme, Stack, ThemeProvider as NavThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useMemo, useState } from 'react';
import { View } from 'react-native';

import { OfflineBanner } from '@/components/offline-banner';
import { languageStorage, SettingsApi } from '@/lib/api';
import { withMonitoring } from '@/lib/monitoring';

SplashScreen.preventAutoHideAsync();

/** Navigation chrome (headers, back button) follows the UI theme, so both modes match. */
function Navigator() {
  const t = useTheme();
  const tr = useT();
  const navTheme = useMemo(() => {
    const base = t.mode === 'dark' ? DarkTheme : DefaultTheme;
    return {
      ...base,
      colors: {
        ...base.colors,
        primary: t.colors.primary,
        background: t.colors.background,
        card: t.colors.surface,
        text: t.colors.text,
        border: t.colors.border,
      },
    };
  }, [t]);
  return (
    <NavThemeProvider value={navTheme}>
      <StatusBar style={t.mode === 'dark' ? 'light' : 'dark'} />
      <View style={{ flex: 1 }}>
        <Stack>
          <Stack.Screen name="index" options={{ title: tr('app.staff.title') }} />
          <Stack.Screen name="scan" options={{ title: tr('scan.title') }} />
          <Stack.Screen name="pay" options={{ title: tr('pay.title') }} />
        </Stack>
        <OfflineBanner />
      </View>
    </NavThemeProvider>
  );
}

function RootLayout() {
  // Platform brand (public settings). Failing to load it keeps the default look: never blocks the app.
  const [brand, setBrand] = useState<BrandInput | null>(null);
  useEffect(() => {
    let cancelled = false;
    // Splash waits only for the saved language (local, fast), so the first screen is in the right language.
    // The brand is a network call: it applies when it arrives and never holds the splash.
    languageStore
      .init(languageStorage)
      .catch(() => {})
      .finally(() => SplashScreen.hideAsync());
    SettingsApi.public()
      .then((s) => {
        if (!cancelled) setBrand(s?.brand ?? null);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, []);

  // TODO(assumption): the user's own light/dark pick (settings screen, M1) is passed as `mode` once it exists.
  return (
    <UiThemeProvider brand={brand}>
      <Navigator />
    </UiThemeProvider>
  );
}

export default withMonitoring(RootLayout);
