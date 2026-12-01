import { useT } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { View } from 'react-native';

import { useSelectedStore } from '@/lib/store-select';

/** Which store prices come from, with "change"; without a store: the call to choose one (prices need a store). */
export function StoreBar() {
  const t = useT();
  const theme = useTheme();
  const store = useSelectedStore();
  if (!store)
    return (
      <Card testID="store-none">
        <AppText>{t('shop.store.none')}</AppText>
        <Button testID="store-choose" title={t('shop.store.choose')} onPress={() => router.push('/store')} />
      </Card>
    );
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }} testID="store-bar">
      <View style={{ flex: 1 }}>
        <AppText variant="label" testID="store-name">
          {t('shop.store.current', { name: store.name ?? store.id })}
        </AppText>
        {store.orderableNow === false && (
          <AppText variant="caption" color={theme.colors.warning}>
            {t('shop.store.closed', { time: store.opensAt ? new Date(store.opensAt).toLocaleTimeString() : '-' })}
          </AppText>
        )}
      </View>
      <Button testID="store-change" variant="ghost" title={t('shop.store.change')} onPress={() => router.push('/store')} />
    </View>
  );
}
