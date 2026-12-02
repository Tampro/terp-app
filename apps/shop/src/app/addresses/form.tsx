import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, TextField, useTheme } from '@terp/ui';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Switch, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { addressProblems, draftOf, EMPTY_ADDRESS, toInput, type AddressDraft, type AddressField } from '@/lib/address-form';
import { errorText } from '@/lib/errors';
import { currentPosition } from '@/lib/location';
import { useLoad } from '@/lib/use-load';
import { AddressApi, MemberApi } from '@/services/shop.service';

/**
 * Add / edit a delivery address. The position (lat / lon) is required by the backend to find the serving store; there is
 * no address search / geocoding API, so it comes from "use my current location", as on the web storefront.
 * TODO(assumption): a postcode search (Korean address API) would fill address + position; not in the backend yet.
 */
export default function AddressForm() {
  return (
    <MemberGate>
      <FormScreen />
    </MemberGate>
  );
}

function FormScreen() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  const existing = useLoad(() => (id ? MemberApi.addresses().then((l) => l.find((a) => a.id === String(id)) ?? null) : Promise.resolve(null)), [id]);
  const t = useT();
  if (existing.loading) return <Loading />;
  if (existing.error) return <ErrorView message={errorText(existing.error, t)} onRetry={existing.reload} retryLabel={t('state.retry')} />;
  return <Form id={id ? String(id) : undefined} initial={existing.data ? draftOf(existing.data) : EMPTY_ADDRESS} />;
}

function Form({ id, initial }: { id?: string; initial: AddressDraft }) {
  const t = useT();
  const theme = useTheme();
  const [d, setD] = useState<AddressDraft>(initial);
  const [shown, setShown] = useState(false);
  const [error, setError] = useState('');
  const [locating, setLocating] = useState(false);
  const problems = addressProblems(d);
  const err = (k: AddressField) => (shown && problems[k] ? t(problems[k] as TranslationKey) : undefined);
  const set = (k: keyof AddressDraft) => (v: string) => setD((x) => ({ ...x, [k]: v }));

  async function locate() {
    setError('');
    setLocating(true);
    try {
      const p = await currentPosition();
      if (p === 'denied') setError(t('shop.store.denied'));
      else if (!p) setError(t('shop.store.locationFailed'));
      else setD((x) => ({ ...x, lat: p.lat, lon: p.lon }));
    } finally {
      setLocating(false);
    }
  }

  async function save() {
    setShown(true);
    setError('');
    if (Object.keys(problems).length > 0) return;
    try {
      if (id) await AddressApi.update(id, toInput(d));
      else await AddressApi.add(toInput(d));
      router.back();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="address-form">
      <Stack.Screen options={{ title: t(id ? 'addr.edit' : 'addr.add') }} />
      <TextField testID="addr-label" label={t('addr.label')} value={d.label} onChangeText={set('label')} maxLength={30} error={err('label')} />
      <TextField testID="addr-recipient" label={t('addr.recipient')} value={d.recipientName} onChangeText={set('recipientName')} maxLength={50} error={err('recipientName')} />
      <TextField testID="addr-phone" label={t('addr.phone')} value={d.phone} onChangeText={set('phone')} keyboardType="phone-pad" maxLength={20} error={err('phone')} />
      <TextField testID="addr-postcode" label={t('addr.postcode')} value={d.postcode} onChangeText={set('postcode')} keyboardType="number-pad" maxLength={5} error={err('postcode')} />
      <TextField testID="addr-address1" label={t('addr.address1')} value={d.address1} onChangeText={set('address1')} maxLength={200} error={err('address1')} />
      <TextField testID="addr-address2" label={t('addr.address2')} value={d.address2} onChangeText={set('address2')} maxLength={200} error={err('address2')} />
      <TextField testID="addr-note" label={t('addr.note')} value={d.deliveryNote} onChangeText={set('deliveryNote')} maxLength={200} error={err('deliveryNote')} />
      <Card>
        <AppText variant="label">{t('addr.position')}</AppText>
        <AppText testID="addr-position" variant="caption" muted>
          {d.lat != null && d.lon != null ? `${d.lat.toFixed(5)}, ${d.lon.toFixed(5)}` : t('addr.noPositionYet')}
        </AppText>
        <Button testID="addr-locate" variant="secondary" title={t('addr.useLocation')} onPress={locate} disabled={locating} />
        {!!err('position') && (
          <AppText testID="addr-position-error" variant="caption" color={theme.colors.danger}>
            {err('position')}
          </AppText>
        )}
      </Card>
      {!initial.isDefault && (
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
          <AppText>{t('addr.setDefault')}</AppText>
          <Switch testID="addr-default" value={d.isDefault} onValueChange={(v) => setD((x) => ({ ...x, isDefault: v }))} accessibilityLabel={t('addr.setDefault')} />
        </View>
      )}
      {!!error && (
        <AppText testID="addr-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="addr-save" title={t('common.save')} onPress={save} />
    </Screen>
  );
}
