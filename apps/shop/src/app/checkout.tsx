import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, TextField, useTheme } from '@terp/ui';
import { router, useFocusEffect } from 'expo-router';
import { useCallback, useState } from 'react';
import { Pressable, View } from 'react-native';

import { CartTotals } from '@/components/cart-totals';
import { MemberGate } from '@/components/member-gate';
import { Segmented } from '@/components/segmented';
import { askAgeVerification, isAgeBlocked } from '@/lib/age-verify';
import { errorText } from '@/lib/errors';
import { formatWon } from '@/lib/money';
import { useSelectedStore } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { normalizePoints, OrderApi, CartApi } from '@/services/order.service';
import { MemberApi } from '@/services/shop.service';

/**
 * C-09 checkout: address (member-service), substitution, note, coupon code and points previewed through the cart
 * (GET cart?couponCode&usePoints, refused ones come back as couponError / pointsError), then place → the order.
 */
export default function Checkout() {
  return (
    <MemberGate>
      <CheckoutScreen />
    </MemberGate>
  );
}

function CheckoutScreen() {
  const t = useT();
  const theme = useTheme();
  const store = useSelectedStore();
  const [coupon, setCoupon] = useState('');
  const [couponApplied, setCouponApplied] = useState('');
  const [pointsText, setPointsText] = useState('');
  const [addressId, setAddressId] = useState<string>();
  const [substitution, setSubstitution] = useState<'ALLOW' | 'DENY'>('ALLOW');
  const [note, setNote] = useState('');
  const [error, setError] = useState('');
  const [pendingOrderNo, setPendingOrderNo] = useState<string>();

  const addresses = useLoad(() => MemberApi.addresses());
  const reloadAddresses = addresses.reload;
  // an address added from here (no address yet) shows when coming back
  useFocusEffect(
    useCallback(() => {
      void reloadAddresses();
    }, [reloadAddresses]),
  );
  const mileage = useLoad(() => OrderApi.mileage().catch(() => ({ balance: 0 })));
  const balance = mileage.data?.balance ?? 0;
  const points = normalizePoints(pointsText, balance);
  const preview = useLoad(
    () => (store ? CartApi.get(store.id, { couponCode: couponApplied, usePoints: points }) : Promise.resolve(null)),
    [store?.id, couponApplied, points],
  );

  /** couponError / pointsError carry a code only (the cart preview does not throw): known codes get a text. */
  const codeText = (code?: string | null) =>
    !code ? undefined : /^(CPN_0(0[7-9]|1[0-2])|MIL_00[3-6])$/.test(code) ? t(`code.${code}` as TranslationKey) : code;

  const list = addresses.data ?? [];
  const selected = addressId ?? list.find((a) => a.isDefault)?.id ?? list[0]?.id;

  if (!store || preview.loading || addresses.loading) return <Loading />;
  if (preview.error && !preview.data)
    return <ErrorView message={errorText(preview.error, t)} onRetry={preview.reload} retryLabel={t('state.retry')} />;
  const cart = preview.data;

  async function place() {
    setError('');
    setPendingOrderNo(undefined);
    if (!store || !selected) return;
    try {
      const order = await OrderApi.place(store.id, {
        addressId: selected,
        substitution,
        note: note.trim() || undefined,
        couponCode: couponApplied || undefined,
        usePoints: points || undefined,
      });
      if (order?.orderNo) router.replace({ pathname: '/orders/[orderNo]', params: { orderNo: order.orderNo } });
    } catch (e) {
      if (isAgeBlocked(e)) return askAgeVerification(t, errorText(e, t), place);
      // ORD_014: an order of this store already waits for payment: its orderNo is in the message
      if ((e as { code?: string })?.code === 'ORD_014') {
        const m = /\b[A-Z]{2}-\d{8}-\d{6}\b/.exec((e as Error).message ?? '');
        setPendingOrderNo(m?.[0]);
      }
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="checkout-screen">
      <AppText variant="label">{t('co.address')}</AppText>
      {list.length === 0 ? (
        <Card testID="co-no-address">
          <AppText muted>{t('co.noAddress')}</AppText>
          <Button testID="co-add-address" variant="secondary" title={t('addr.add')} onPress={() => router.push('/addresses/form')} />
        </Card>
      ) : (
        list.map((a) => (
          <Pressable
            key={a.id}
            testID={`co-address-${a.id}`}
            accessibilityRole="radio"
            accessibilityState={{ checked: a.id === selected }}
            onPress={() => setAddressId(a.id)}
            style={{
              padding: 12,
              borderRadius: theme.radius.md,
              borderWidth: 2,
              borderColor: a.id === selected ? theme.colors.primary : theme.colors.border,
              backgroundColor: theme.colors.surface,
            }}>
            <AppText variant="label">{a.label ?? '-'}</AppText>
            <AppText variant="caption">{[a.recipientName, a.phone].filter(Boolean).join(' · ')}</AppText>
            <AppText variant="caption" muted>
              {[a.address1, a.address2].filter(Boolean).join(' ')}
            </AppText>
          </Pressable>
        ))
      )}

      <AppText variant="label">{t('co.substitution')}</AppText>
      <Segmented
        testID="co-sub"
        value={substitution}
        onChange={setSubstitution}
        options={[
          { key: 'ALLOW', label: t('co.sub.ALLOW') },
          { key: 'DENY', label: t('co.sub.DENY') },
        ]}
      />
      <TextField testID="co-note" label={t('co.note')} value={note} onChangeText={setNote} maxLength={200} />

      <View style={{ flexDirection: 'row', gap: 8, alignItems: 'flex-end' }}>
        <View style={{ flex: 1 }}>
          <TextField
            testID="co-coupon"
            label={t('co.couponCode')}
            value={coupon}
            onChangeText={setCoupon}
            autoCapitalize="characters"
            maxLength={30}
            error={codeText(cart?.couponError)}
          />
        </View>
        <Button testID="co-coupon-apply" variant="secondary" title={t('co.apply')} onPress={() => setCouponApplied(coupon.trim().toUpperCase())} />
      </View>
      <TextField
        testID="co-points"
        label={t('co.usePoints', { n: balance.toLocaleString('en-US') })}
        value={pointsText}
        onChangeText={setPointsText}
        keyboardType="number-pad"
        hint={points > 0 ? `→ ${points.toLocaleString('en-US')}` : undefined}
        error={codeText(cart?.pointsError)}
      />

      {cart && <CartTotals cart={cart} />}
      {!!error && (
        <AppText testID="co-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {pendingOrderNo && (
        <Button
          testID="co-open-pending"
          variant="secondary"
          title={t('co.openPending')}
          onPress={() => router.replace({ pathname: '/orders/[orderNo]', params: { orderNo: pendingOrderNo } })}
        />
      )}
      <Button
        testID="co-place"
        title={t('co.place', { amount: formatWon(cart?.total) })}
        disabled={!selected || cart?.minimumReached === false || cart?.orderableNow === false}
        onPress={place}
      />
    </Screen>
  );
}
