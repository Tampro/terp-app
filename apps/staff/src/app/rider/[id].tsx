import { useT } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Alert, Linking, View } from 'react-native';

import { errorText } from '@/lib/errors';
import { formatAmount } from '@/lib/format';
import { openHttps } from '@/lib/open-url';
import { useLoad } from '@/lib/use-load';
import { mapUrl, nextAction, RiderApi, STATUS_KEY, telUrl } from '@/services/rider.service';

/**
 * S-16 delivery detail: destination (plain phone for the rider), items, total; call / map; pick up (ASSIGNED) or
 * deliver (PICKED_UP) after a confirmation. DLV_006 (changed meanwhile) / DLV_005 (wrong status) reload the delivery.
 */
export default function DeliveryDetail() {
  const t = useT();
  const theme = useTheme();
  const { id: raw } = useLocalSearchParams<{ id?: string }>();
  const id = typeof raw === 'string' ? raw : '';
  const detail = useLoad(() => RiderApi.detail(id), [id]);
  const [error, setError] = useState('');

  if (detail.loading) return <Loading />;
  if (detail.error || !detail.data)
    return <ErrorView message={errorText(detail.error, t)} onRetry={detail.reload} retryLabel={t('state.retry')} testID="rider-detail-error" />;

  const d = detail.data.delivery ?? {};
  const dest = detail.data.destination ?? {};
  const action = nextAction(d.status);
  const tel = telUrl(dest.phone);
  const map = mapUrl(dest);

  async function run() {
    setError('');
    try {
      if (action === 'pickUp') await RiderApi.pickUp(id);
      else if (action === 'deliver') await RiderApi.deliver(id);
      await detail.reload();
    } catch (e) {
      const code = (e as { code?: string })?.code;
      setError(code === 'DLV_006' || code === 'DLV_005' ? t('rider.changed') : errorText(e, t));
      if (code === 'DLV_006' || code === 'DLV_005') await detail.reload();
    }
  }

  function confirm() {
    const msg = t(action === 'pickUp' ? 'rider.confirmPickUp' : 'rider.confirmDeliver', { no: d.orderNo ?? '' });
    return new Promise<void>((resolve) =>
      Alert.alert(t('common.confirm'), msg, [
        { text: t('common.cancel'), style: 'cancel', onPress: () => resolve() },
        { text: t('common.confirm'), onPress: () => void run().finally(resolve) },
      ]),
    );
  }

  return (
    <Screen scroll testID="rider-detail">
      <Stack.Screen options={{ title: d.orderNo ?? '' }} />
      <Card>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
          <AppText variant="subtitle">{d.orderNo ?? '-'}</AppText>
          <AppText testID="rider-status">{d.status ? t(STATUS_KEY[d.status]) : '-'}</AppText>
        </View>
        {!!dest.storeName && <AppText muted>{dest.storeName}</AppText>}
        {d.status === 'CANCELLED' && (
          <AppText color={theme.colors.danger}>{t('rider.cancelled', { reason: d.cancelReason ?? '-' })}</AppText>
        )}
      </Card>

      <Card>
        <AppText variant="label">{t('rider.recipient')}</AppText>
        <AppText>{dest.recipientName ?? '-'}</AppText>
        <AppText selectable>{dest.phone ?? '-'}</AppText>
        <AppText selectable>{[dest.postcode, dest.address1, dest.address2].filter(Boolean).join(' ') || '-'}</AppText>
        {!!dest.deliveryNote && (
          <AppText variant="caption">
            {t('rider.note')}: {dest.deliveryNote}
          </AppText>
        )}
        {!!dest.note && <AppText variant="caption">{dest.note}</AppText>}
        <View style={{ flexDirection: 'row', gap: 8 }}>
          {tel && <Button testID="rider-call" variant="secondary" title={t('rider.call')} onPress={() => Linking.openURL(tel)} style={{ flex: 1 }} />}
          {map && <Button testID="rider-map" variant="secondary" title={t('rider.map')} onPress={() => openHttps(map)} style={{ flex: 1 }} />}
        </View>
      </Card>

      <Card>
        <AppText variant="label">{t('rider.items')}</AppText>
        {(dest.lines ?? []).map((l, i) => (
          <View key={`${l.name}-${i}`} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <AppText style={{ flexShrink: 1 }}>{l.name ?? '-'}</AppText>
            <AppText>× {l.quantity ?? 0}</AppText>
          </View>
        ))}
        {/* TODO(assumption): total shown as a plain number; Homeplus amounts are won (web useWon) — currency formatting with the shop app */}
        {dest.total != null && <AppText variant="label">{t('rider.total', { amount: formatAmount(dest.total) })}</AppText>}
      </Card>

      {!!error && (
        <AppText testID="rider-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {action ? (
        <Button testID="rider-action" title={t(action === 'pickUp' ? 'rider.pickUp' : 'rider.deliver')} onPress={confirm} />
      ) : null}
      {d.status === 'PICKED_UP' && (
        <AppText variant="caption" muted>
          {t('rider.noFail')}
        </AppText>
      )}
    </Screen>
  );
}
