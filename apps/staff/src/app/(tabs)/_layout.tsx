import { Ionicons } from '@expo/vector-icons';
import { useT } from '@terp/i18n';
import { useTheme } from '@terp/ui';
import { Tabs } from 'expo-router/js-tabs';

import { useUnreadCount, useUnreadPolling } from '@/lib/unread';

export default function TabsLayout() {
  const t = useT();
  const theme = useTheme();
  const unread = useUnreadCount();
  useUnreadPolling();
  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: theme.colors.primary,
        tabBarInactiveTintColor: theme.colors.textMuted,
        tabBarStyle: { backgroundColor: theme.colors.surface, borderTopColor: theme.colors.border },
        headerStyle: { backgroundColor: theme.colors.surface },
        headerTintColor: theme.colors.text,
      }}>
      <Tabs.Screen
        name="index"
        options={{
          title: t('tab.home'),
          tabBarButtonTestID: 'tab-home',
          tabBarIcon: ({ color, size }) => <Ionicons name="home-outline" color={color as string} size={size} />,
        }}
      />
      <Tabs.Screen
        name="inbox"
        options={{
          title: t('tab.inbox'),
          tabBarButtonTestID: 'tab-inbox',
          tabBarBadge: unread > 0 ? (unread > 99 ? '99+' : unread) : undefined,
          tabBarIcon: ({ color, size }) => <Ionicons name="notifications-outline" color={color as string} size={size} />,
        }}
      />
      <Tabs.Screen
        name="me"
        options={{
          title: t('tab.me'),
          tabBarButtonTestID: 'tab-me',
          tabBarIcon: ({ color, size }) => <Ionicons name="person-circle-outline" color={color as string} size={size} />,
        }}
      />
    </Tabs>
  );
}
