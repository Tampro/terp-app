import { languageStore, useT } from '@terp/i18n';
import { Loading, ThemeProvider as UiThemeProvider, useTheme } from '@terp/ui';
import { DarkTheme, DefaultTheme, Stack, ThemeProvider as NavThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useMemo } from 'react';
import { View } from 'react-native';

import { OfflineBanner } from '@/components/offline-banner';
import { languageStorage } from '@/lib/api';
import { customer, useCustomer } from '@/lib/customer';
import { recent } from '@/lib/recent';
import { storeSelect } from '@/lib/store-select';

SplashScreen.preventAutoHideAsync();

function Navigator() {
  const theme = useTheme();
  const t = useT();
  const c = useCustomer();
  const navTheme = useMemo(() => {
    const base = theme.mode === 'dark' ? DarkTheme : DefaultTheme;
    return {
      ...base,
      colors: { ...base.colors, primary: theme.colors.primary, background: theme.colors.background, card: theme.colors.surface, text: theme.colors.text, border: theme.colors.border },
    };
  }, [theme]);
  if (c.status === 'restoring') return <Loading testID="shop-restoring" />;
  return (
    <NavThemeProvider value={navTheme}>
      <StatusBar style={theme.mode === 'dark' ? 'light' : 'dark'} />
      <View style={{ flex: 1 }}>
        {/* browsing is public: no protected group; account screens ask for login themselves */}
        <Stack>
          <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
          <Stack.Screen name="item/[id]" options={{ title: '' }} />
          <Stack.Screen name="category/[id]" options={{ title: '' }} />
          <Stack.Screen name="collection/[id]" options={{ title: '' }} />
          <Stack.Screen name="store" options={{ title: t('shop.store.choose'), presentation: 'modal' }} />
          <Stack.Screen name="checkout" options={{ title: t('co.title') }} />
          <Stack.Screen name="orders/index" options={{ title: t('ord.title') }} />
          <Stack.Screen name="orders/[orderNo]" options={{ title: '' }} />
          <Stack.Screen name="orders/aftersale" options={{ title: '' }} />
          <Stack.Screen name="mileage" options={{ title: t('mil.title') }} />
          <Stack.Screen name="addresses/index" options={{ title: t('addr.title') }} />
          <Stack.Screen name="addresses/form" options={{ title: '' }} />
          <Stack.Screen name="help/index" options={{ title: t('help.title') }} />
          <Stack.Screen name="help/[page]" options={{ title: '' }} />
          <Stack.Screen name="callback" options={{ headerShown: false }} />
          <Stack.Screen name="reviews/index" options={{ title: t('rv.mine') }} />
          <Stack.Screen name="reviews/item" options={{ title: '' }} />
          <Stack.Screen name="reviews/write" options={{ title: '' }} />
          <Stack.Screen name="inquiries/index" options={{ title: t('iq.mine') }} />
          <Stack.Screen name="inquiries/ask" options={{ title: '' }} />
          <Stack.Screen name="inquiries/[id]" options={{ title: '' }} />
          <Stack.Screen name="join" options={{ title: t('shop.join.title'), presentation: 'modal' }} />
        </Stack>
        <OfflineBanner />
      </View>
    </NavThemeProvider>
  );
}

export default function RootLayout() {
  useEffect(() => {
    Promise.all([languageStore.init(languageStorage).catch(() => {}), storeSelect.init(), recent.init()])
      .then(() => customer.restore())
      .finally(() => SplashScreen.hideAsync());
  }, []);
  // TODO(assumption): the shop's own brand (Homeplus red?) is not in an API yet: platform default theme for now.
  return (
    <UiThemeProvider>
      <Navigator />
    </UiThemeProvider>
  );
}
