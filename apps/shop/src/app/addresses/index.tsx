import { useT } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { router, Stack, useFocusEffect } from 'expo-router';
import { useCallback, useState } from 'react';
import { Alert, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { MAX_ADDRESSES } from '@/lib/address-form';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { AddressApi, MemberApi, type Address } from '@/services/shop.service';

/**
 * My delivery addresses (FR-MEM, member-service): default first, the store that serves each one, make default, edit,
 * delete (the newest remaining one becomes default), add up to 10 (MEM_008).
 */
export default function Addresses() {
  return (
    <MemberGate>
      <AddressesScreen />
    </MemberGate>
  );
}

function AddressesScreen() {
  const t = useT();
  const theme = useTheme();
  const list = useLoad(() => MemberApi.addresses());
  const [error, setError] = useState('');
  const reload = list.reload;
  // back from the form → show the saved address
  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );

  async function act(fn: () => Promise<unknown>) {
    setError('');
    try {
      await fn();
      await list.reload();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  function remove(a: Address) {
    Alert.alert(t('common.delete'), t('addr.deleteConfirm', { label: a.label ?? '' }), [
      { text: t('common.cancel'), style: 'cancel' },
      { text: t('common.delete'), style: 'destructive', onPress: () => void act(() => AddressApi.remove(String(a.id))) },
    ]);
  }

  if (list.loading && !list.data) return <Loading />;
  if (list.error) return <ErrorView message={errorText(list.error, t)} onRetry={list.reload} retryLabel={t('state.retry')} testID="addresses-error" />;
  const rows = list.data ?? [];
  const full = rows.length >= MAX_ADDRESSES;

  return (
    <Screen scroll testID="addresses">
      <Stack.Screen options={{ title: t('addr.title') }} />
      {rows.length === 0 && <EmptyView title={t('addr.empty')} testID="addresses-empty" />}
      {rows.map((a) => (
        <Card key={a.id} testID={`address-${a.id}`}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
            <AppText variant="label" style={{ flex: 1 }}>
              {a.label ?? '-'}
            </AppText>
            {a.isDefault && (
              <AppText variant="caption" color={theme.colors.primary} testID={`address-${a.id}-default`}>
                {t('addr.default')}
              </AppText>
            )}
          </View>
          <AppText>
            {a.recipientName} · {a.phone}
          </AppText>
          <AppText variant="caption" muted>
            [{a.postcode}] {[a.address1, a.address2].filter(Boolean).join(' ')}
          </AppText>
          <AppText variant="caption" color={a.servingStore ? theme.colors.success : theme.colors.danger}>
            {a.servingStore ? t('addr.servedBy', { store: a.servingStore.name ?? '' }) : t('addr.notServed')}
          </AppText>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
            {!a.isDefault && (
              <Button testID={`address-${a.id}-make-default`} variant="secondary" title={t('addr.makeDefault')} onPress={() => act(() => AddressApi.makeDefault(String(a.id)))} />
            )}
            <Button
              testID={`address-${a.id}-edit`}
              variant="secondary"
              title={t('common.edit')}
              onPress={() => router.push({ pathname: '/addresses/form', params: { id: String(a.id) } })}
            />
            <Button testID={`address-${a.id}-delete`} variant="ghost" title={t('common.delete')} onPress={() => remove(a)} />
          </View>
        </Card>
      ))}
      {!!error && (
        <AppText testID="addresses-error-text" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {full ? (
        <AppText variant="caption" muted testID="addresses-full">
          {t('addr.full', { n: MAX_ADDRESSES })}
        </AppText>
      ) : (
        <Button testID="addresses-add" title={t('addr.add')} onPress={() => router.push('/addresses/form')} />
      )}
    </Screen>
  );
}
