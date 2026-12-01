import { languageStore, useT } from '@terp/i18n';
import { Loading, ThemeProvider as UiThemeProvider, useTheme, type BrandInput } from '@terp/ui';
import { DarkTheme, DefaultTheme, Stack, ThemeProvider as NavThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useMemo, useState } from 'react';
import { View } from 'react-native';

import { OfflineBanner } from '@/components/offline-banner';
import { languageStorage, SettingsApi } from '@/lib/api';
import { company, useCompany } from '@/lib/company';
import { withMonitoring } from '@/lib/monitoring';
import { preferences, useThemeMode } from '@/lib/preferences';
import { session, useSession } from '@/lib/session';

SplashScreen.preventAutoHideAsync();

/**
 * Routes: (auth) only while signed out, everything else only while signed in (Stack.Protected). A guard flip (login,
 * logout, expired session) moves the user to the first screen of the allowed group by itself.
 */
function Navigator() {
  const theme = useTheme();
  const t = useT();
  const s = useSession();
  const navTheme = useMemo(() => {
    const base = theme.mode === 'dark' ? DarkTheme : DefaultTheme;
    return {
      ...base,
      colors: {
        ...base.colors,
        primary: theme.colors.primary,
        background: theme.colors.background,
        card: theme.colors.surface,
        text: theme.colors.text,
        border: theme.colors.border,
      },
    };
  }, [theme]);

  if (s.status === 'restoring') return <Loading testID="session-restoring" />;
  const signedIn = s.status === 'signedIn';

  return (
    <NavThemeProvider value={navTheme}>
      <StatusBar style={theme.mode === 'dark' ? 'light' : 'dark'} />
      <View style={{ flex: 1 }}>
        <Stack>
          <Stack.Protected guard={signedIn}>
            <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
            <Stack.Screen name="profile/edit" options={{ title: t('me.edit') }} />
            <Stack.Screen name="profile/password" options={{ title: t('me.password') }} />
            <Stack.Screen name="settings" options={{ title: t('me.settings') }} />
            <Stack.Screen name="documents" options={{ title: t('me.documents') }} />
            <Stack.Screen name="records" options={{ title: t('me.records') }} />
            <Stack.Screen name="calendar" options={{ title: t('me.calendar') }} />
            <Stack.Screen name="interviews" options={{ title: t('me.interviews') }} />
            <Stack.Screen name="approvals" options={{ title: t('me.approvals') }} />
            <Stack.Screen name="chat/[userId]" options={{ title: '' }} />
            <Stack.Screen name="rider/[id]" options={{ title: '' }} />
            <Stack.Screen name="tickets/index" options={{ title: t('tk.title') }} />
            <Stack.Screen name="tickets/[id]" options={{ title: '' }} />
            <Stack.Screen name="scan" options={{ title: t('scan.title') }} />
            <Stack.Screen name="pay" options={{ title: t('pay.title') }} />
          </Stack.Protected>
          <Stack.Protected guard={!signedIn}>
            <Stack.Screen name="(auth)" options={{ headerShown: false }} />
          </Stack.Protected>
        </Stack>
        <OfflineBanner />
      </View>
    </NavThemeProvider>
  );
}

function RootLayout() {
  const s = useSession();
  const companySettings = useCompany();
  const userMode = useThemeMode();
  const [platformBrand, setPlatformBrand] = useState<BrandInput | null>(null);

  useEffect(() => {
    let cancelled = false;
    // Splash waits only for local reads (language, theme pick) + the session check; the platform brand never holds it.
    Promise.all([languageStore.init(languageStorage).catch(() => {}), preferences.init().catch(() => {})])
      .then(() => session.restore())
      .finally(() => SplashScreen.hideAsync());
    SettingsApi.public()
      .then((p) => {
        if (!cancelled) setPlatformBrand(p?.brand ?? null);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
    };
  }, []);

  // company brand + time zone once signed in (cleared on sign-out by lib/company)
  const superAdmin = s.status === 'signedIn' && s.me.superAdmin === true;
  useEffect(() => {
    if (s.status === 'signedIn' && !superAdmin) company.load();
  }, [s.status, superAdmin]);

  const brand = (s.status === 'signedIn' && companySettings?.brand) || platformBrand;
  return (
    <UiThemeProvider brand={brand} mode={userMode}>
      <Navigator />
    </UiThemeProvider>
  );
}

export default withMonitoring(RootLayout);
