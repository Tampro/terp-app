import { Ionicons } from '@expo/vector-icons';
import { useT } from '@terp/i18n';
import { useTheme } from '@terp/ui';
import { Tabs } from 'expo-router/js-tabs';

export default function ShopTabs() {
  const t = useT();
  const theme = useTheme();
  const icon = (name: keyof typeof Ionicons.glyphMap) =>
    function TabIcon({ color, size }: { color: unknown; size: number }) {
      return <Ionicons name={name} color={color as string} size={size} />;
    };
  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: theme.colors.primary,
        tabBarInactiveTintColor: theme.colors.textMuted,
        tabBarStyle: { backgroundColor: theme.colors.surface, borderTopColor: theme.colors.border },
        headerStyle: { backgroundColor: theme.colors.surface },
        headerTintColor: theme.colors.text,
      }}>
      <Tabs.Screen name="index" options={{ title: t('shop.title'), tabBarLabel: t('shop.tab.home'), tabBarButtonTestID: 'tab-home', tabBarIcon: icon('home-outline') }} />
      <Tabs.Screen name="categories" options={{ title: t('shop.tab.categories'), tabBarButtonTestID: 'tab-categories', tabBarIcon: icon('grid-outline') }} />
      <Tabs.Screen name="search" options={{ title: t('shop.tab.search'), tabBarButtonTestID: 'tab-search', tabBarIcon: icon('search-outline') }} />
      <Tabs.Screen name="cart" options={{ title: t('shop.tab.cart'), tabBarButtonTestID: 'tab-cart', tabBarIcon: icon('cart-outline') }} />
      <Tabs.Screen name="account" options={{ title: t('shop.tab.account'), tabBarButtonTestID: 'tab-account', tabBarIcon: icon('person-outline') }} />
    </Tabs>
  );
}
