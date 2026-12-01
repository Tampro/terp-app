import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, useTheme } from '@terp/ui';
import * as Location from 'expo-location';
import { router } from 'expo-router';
import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { useCustomer } from '@/lib/customer';
import { errorText } from '@/lib/errors';
import { storeSelect } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { MemberApi, ShopApi } from '@/services/shop.service';

/**
 * C-04 choose the store: from the phone's location (asked here, after the explanation — FR-APP-001) through
 * /public/shop/{slug}/resolve, or from a saved address's serving store (members). There is no store list endpoint.
 * Adding / editing addresses needs geocoding (lat / lon): comes with checkout (C-08).
 */
export default function ChooseStore() {
  const t = useT();
  const theme = useTheme();
  const c = useCustomer();
  const [error, setError] = useState('');
  const addresses = useLoad(() => (c.status === 'member' ? MemberApi.addresses() : Promise.resolve([])), [c.status]);

  async function useLocation() {
    setError('');
    const perm = await Location.requestForegroundPermissionsAsync();
    if (perm.status !== 'granted') return setError(t('shop.store.denied'));
    // GPS (High) works without Google's network location (Balanced asked to turn on "Location Accuracy" and failed
    // when refused, seen 2026-12-01 on the emulator); fall back to the last known fix.
    let pos: Location.LocationObject | null = null;
    try {
      pos = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.High });
    } catch {
      pos = await Location.getLastKnownPositionAsync().catch(() => null);
    }
    if (!pos) return setError(t('shop.store.locationFailed'));
    try {
      const r = await ShopApi.resolve(pos.coords.latitude, pos.coords.longitude);
      if (!r?.store?.id) return setError(t('shop.store.noServing'));
      await storeSelect.set({ id: r.store.id, name: r.store.name, orderableNow: r.orderableNow, opensAt: r.opensAt, source: 'location' });
      router.back();
    } catch (e) {
      setError((e as { code?: string })?.code === 'STO_010' ? t('shop.store.noServing') : errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="store-screen">
      <Card>
        <AppText muted>{t('shop.store.locationWhy')}</AppText>
        <Button testID="store-use-location" title={t('shop.store.useLocation')} onPress={useLocation} />
      </Card>
      {!!error && (
        <AppText testID="store-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {(addresses.data ?? []).length > 0 && (
        <View style={{ gap: 8 }}>
          <AppText variant="label">{t('shop.store.addresses')}</AppText>
          {(addresses.data ?? []).map((a) => {
            const s = a.servingStore;
            return (
              <Pressable
                key={a.id}
                testID={`store-address-${a.id}`}
                accessibilityRole="button"
                accessibilityState={{ disabled: !s?.id }}
                disabled={!s?.id}
                onPress={async () => {
                  if (!s?.id) return;
                  await storeSelect.set({ id: s.id, name: s.name, orderableNow: s.orderableNow, opensAt: s.opensAt, source: 'address' });
                  router.back();
                }}
                style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 2, opacity: s?.id ? 1 : 0.6 }}>
                <AppText variant="label">
                  {a.label ?? '-'}
                  {a.isDefault ? ' ★' : ''}
                </AppText>
                <AppText variant="caption" muted>
                  {[a.address1, a.address2].filter(Boolean).join(' ')}
                </AppText>
                <AppText variant="caption" color={s?.id ? theme.colors.primary : theme.colors.danger}>
                  {s?.name ?? t('shop.store.noServing')}
                </AppText>
              </Pressable>
            );
          })}
        </View>
      )}
    </Screen>
  );
}
