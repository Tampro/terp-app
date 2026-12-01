import { useT } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Alert, View } from 'react-native';

import { AftersaleSection } from '@/components/aftersale-list';
import { CartTotals } from '@/components/cart-totals';
import { MemberGate } from '@/components/member-gate';
import { errorText } from '@/lib/errors';
import { formatWon } from '@/lib/money';
import { canCancel, canPay, DELIVERY_STATUS_KEY, ORDER_STATUS_KEY, statusColor } from '@/lib/order-status';
import { useLoad } from '@/lib/use-load';
import { usePolling } from '@/lib/use-polling';
import { OrderApi } from '@/services/order.service';

/** Sandbox payment buttons: development builds with EXPO_PUBLIC_PAYMENT_SANDBOX=1 only (the backend flag decides too). */
const SANDBOX = __DEV__ && process.env.EXPO_PUBLIC_PAYMENT_SANDBOX === '1';

/**
 * C-11 order detail + C-10 payment entry. Real card payment = Smartro: the backend prepares form parameters, the PG page
 * runs in a WebView (pattern proven in the staff PoC) — the PG's mobile flow / return URL is not ready yet (G-09), so the
 * screen says so. Paid orders show the delivery status (polled every 30 s while open).
 */
export default function OrderDetail() {
  return (
    <MemberGate>
      <OrderScreen />
    </MemberGate>
  );
}

function OrderScreen() {
  const t = useT();
  const theme = useTheme();
  const { orderNo: raw } = useLocalSearchParams<{ orderNo?: string }>();
  const orderNo = typeof raw === 'string' ? raw : '';
  const order = useLoad(() => OrderApi.get(orderNo), [orderNo]);
  const [error, setError] = useState('');
  const [payNote, setPayNote] = useState(false);
  const o = order.data;
  // no immediate tick: useLoad already loaded the order
  usePolling(() => order.reload(), 30_000, !!o && (o.status === 'PAID' || o.status === 'PENDING_PAYMENT'), false);

  if (order.loading) return <Loading />;
  if (order.error || !o) return <ErrorView message={errorText(order.error, t)} onRetry={order.reload} retryLabel={t('state.retry')} />;

  async function act(fn: () => Promise<unknown>) {
    setError('');
    try {
      await fn();
      await order.reload();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  async function pay() {
    setError('');
    try {
      await OrderApi.preparePayment(orderNo);
      // TODO(assumption): open the Smartro mobile page with formParams in a WebView once the PG mobile flow exists (G-09)
      setPayNote(true);
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  function cancel() {
    return new Promise<void>((resolve) =>
      Alert.alert(t('ord.cancel'), t('ord.cancelConfirm', { no: orderNo }), [
        { text: t('common.cancel'), style: 'cancel', onPress: () => resolve() },
        { text: t('common.confirm'), style: 'destructive', onPress: () => void act(() => OrderApi.cancel(orderNo)).finally(resolve) },
      ]),
    );
  }

  return (
    <Screen scroll testID="order-detail">
      <Stack.Screen options={{ title: orderNo }} />
      <Card>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
          <AppText variant="subtitle">{o.orderNo}</AppText>
          <AppText testID="order-status" color={statusColor(o.status, theme)}>
            {o.status ? t(ORDER_STATUS_KEY[o.status]) : '-'}
          </AppText>
        </View>
        {!!o.storeName && <AppText muted>{o.storeName}</AppText>}
        {o.deliveryStatus && (
          <AppText testID="order-delivery">{t('ord.delivery', { status: t(DELIVERY_STATUS_KEY[o.deliveryStatus]) })}</AppText>
        )}
        {!!o.failureReason && <AppText color={theme.colors.danger}>{o.failureReason}</AppText>}
        {o.status === 'PENDING_PAYMENT' && (
          <AppText variant="caption" muted>
            {t('ord.expiresHint')}
          </AppText>
        )}
      </Card>

      <Card>
        {(o.lines ?? []).map((l, i) => (
          <View key={`${l.itemId}-${i}`}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
            <AppText style={{ flex: 1 }}>
              {l.name ?? '-'} × {l.quantity ?? 0}
              {l.cancelledQuantity ? ` (${t('ord.cancelledQty', { n: l.cancelledQuantity })})` : ''}
            </AppText>
            <AppText>{formatWon(l.lineTotal)}</AppText>
          </View>
            {/* C-13: one review per delivered item (the backend refuses a second one or after 30 days) */}
            {o.deliveryStatus === 'DELIVERED' && !!l.itemId && (l.quantity ?? 0) > (l.cancelledQuantity ?? 0) && (
              <Button
                testID={`order-review-${l.itemId}`}
                variant="ghost"
                title={t('rv.write')}
                onPress={() => router.push({ pathname: '/reviews/write', params: { orderNo, itemId: String(l.itemId), itemName: l.name ?? '' } })}
              />
            )}
          </View>
        ))}
      </Card>
      <CartTotals cart={{ ...o, bagRequested: Number(o.bagFee ?? 0) > 0 }} />
      {o.adjustedAmount != null && Number(o.adjustedAmount) !== 0 && (
        <AppText variant="caption">{t('ord.adjusted', { amount: formatWon(o.adjustedAmount) })}</AppText>
      )}
      <Card>
        <AppText variant="label">{o.recipientName ?? '-'}</AppText>
        <AppText variant="caption">{o.phone}</AppText>
        <AppText variant="caption" muted>
          {[o.address1, o.address2].filter(Boolean).join(' ')}
        </AppText>
      </Card>

      {!!error && (
        <AppText testID="order-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {canPay(o.status) && (
        <>
          <Button testID="order-pay" title={t('ord.pay', { amount: formatWon(o.total) })} onPress={pay} />
          {payNote && (
            <AppText testID="order-pay-note" variant="caption" color={theme.colors.warning}>
              {t('ord.payNotReady')}
            </AppText>
          )}
          {SANDBOX && (
            <Card testID="order-sandbox">
              <AppText variant="caption">{t('ord.sandbox')}</AppText>
              <View style={{ flexDirection: 'row', gap: 8 }}>
                <Button testID="order-sandbox-ok" title={t('ord.sandboxOk')} onPress={() => act(() => OrderApi.sandboxPay(orderNo, 'APPROVED'))} style={{ flex: 1 }} />
                <Button testID="order-sandbox-fail" variant="secondary" title={t('ord.sandboxFail')} onPress={() => act(() => OrderApi.sandboxPay(orderNo, 'DECLINED'))} style={{ flex: 1 }} />
              </View>
            </Card>
          )}
        </>
      )}
      {/* C-12a: returns / exchanges only once the order is delivered (backend RET_001) */}
      {o.deliveryStatus === 'DELIVERED' && <AftersaleSection orderNo={orderNo} />}
      <Button
        testID="order-ask"
        variant="ghost"
        title={t('iq.askAboutOrder')}
        onPress={() => router.push({ pathname: '/inquiries/ask', params: { orderNo } })}
      />
      {canCancel(o.status) ? (
        <Button testID="order-cancel" variant="danger" title={t('ord.cancel')} onPress={cancel} />
      ) : o.status === 'PAID' ? (
        <AppText variant="caption" muted>
          {t('ord.paidNoCancel')}
        </AppText>
      ) : null}
    </Screen>
  );
}
