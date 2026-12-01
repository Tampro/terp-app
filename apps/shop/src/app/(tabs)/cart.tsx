import { useT } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { RefreshControl, ScrollView, Switch, View } from 'react-native';

import { CartTotals } from '@/components/cart-totals';
import { MemberGate } from '@/components/member-gate';
import { StoreBar } from '@/components/store-bar';
import { errorText } from '@/lib/errors';
import { formatWon } from '@/lib/money';
import { useSelectedStore } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { CartApi, maxQty, type Cart, type CartLine } from '@/services/order.service';

/** C-08 cart of the selected store (server-side, so it follows the member across PC / phone: C-17). */
export default function CartTab() {
  return (
    <MemberGate>
      <CartScreen />
    </MemberGate>
  );
}

function CartScreen() {
  const t = useT();
  const theme = useTheme();
  const store = useSelectedStore();
  const cart = useLoad(() => (store ? CartApi.get(store.id) : Promise.resolve(null)), [store?.id]);
  const [data, setData] = useState<Cart | null>(null);
  const [error, setError] = useState('');
  const view = data ?? cart.data;

  if (!store)
    return (
      <View style={{ padding: 16 }}>
        <StoreBar />
      </View>
    );
  if (cart.loading) return <Loading />;
  if (cart.error && !view) return <ErrorView message={errorText(cart.error, t)} onRetry={cart.reload} retryLabel={t('state.retry')} />;

  /** every change returns the full cart: show it as is */
  async function change(fn: () => Promise<Cart>) {
    setError('');
    try {
      setData(await fn());
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  const lines = view?.lines ?? [];
  const hasAvailable = lines.some((l) => l.available !== false && !l.soldOut);
  return (
    <ScrollView
      testID="cart-screen"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 12 }}
      refreshControl={
        <RefreshControl
          refreshing={cart.refreshing}
          onRefresh={async () => {
            setData(null);
            await cart.reload();
          }}
          tintColor={theme.colors.primary}
        />
      }>
      <StoreBar />
      {lines.length === 0 ? (
        <EmptyView title={t('cart.empty')} testID="cart-empty" />
      ) : (
        <>
          {lines.map((l) => (
            <CartRow
              key={l.itemId}
              line={l}
              onQty={(q) => change(() => CartApi.setQty(store.id, l.itemId ?? '', q))}
              onRemove={() => change(() => CartApi.remove(store.id, l.itemId ?? ''))}
            />
          ))}
          <Card>
            <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
              <AppText>{t('cart.bag', { fee: formatWon(view?.bagFee) })}</AppText>
              <Switch
                testID="cart-bag"
                value={!!view?.bagRequested}
                onValueChange={(v) => change(() => CartApi.bag(store.id, v))}
              />
            </View>
          </Card>
          {view && <CartTotals cart={view} />}
          {view?.orderableNow === false && (
            <AppText color={theme.colors.warning} testID="cart-closed">
              {t('cart.closed', { time: view.opensAt ? new Date(view.opensAt).toLocaleString() : '-' })}
            </AppText>
          )}
          {!!error && (
            <AppText color={theme.colors.danger} testID="cart-error">
              {error}
            </AppText>
          )}
          <Button
            testID="cart-checkout"
            title={t('cart.checkout')}
            disabled={!hasAvailable || view?.minimumReached === false || view?.orderableNow === false}
            onPress={() => router.push('/checkout')}
          />
        </>
      )}
    </ScrollView>
  );
}

function CartRow({ line, onQty, onRemove }: { line: CartLine; onQty: (q: number) => Promise<void>; onRemove: () => Promise<void> }) {
  const t = useT();
  const theme = useTheme();
  const q = line.quantity ?? 1;
  const off = line.available === false || !!line.soldOut;
  return (
    <Card testID={`cart-line-${line.itemId}`} style={{ opacity: off ? 0.6 : 1 }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flex: 1 }}>
          {line.name ?? '-'}
        </AppText>
        {line.buyQty ? (
          <AppText variant="caption" color={theme.colors.primary}>
            {t('cart.plusOne', { n: line.buyQty })}
          </AppText>
        ) : null}
      </View>
      {off ? (
        <AppText variant="caption" color={theme.colors.danger}>
          {line.soldOut ? t('shop.soldOut') : t('cart.unavailable')}
        </AppText>
      ) : (
        <AppText muted>{formatWon(line.salePrice)}</AppText>
      )}
      {Number(line.promoDiscount ?? 0) > 0 && (
        <AppText variant="caption" color={theme.colors.success}>
          {t('cart.plusOneSaved', { name: line.promoName ?? '', amount: formatWon(line.promoDiscount) })}
        </AppText>
      )}
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
        <Button testID={`cart-line-${line.itemId}-minus`} variant="secondary" title="−" disabled={off || q <= 1} onPress={() => onQty(q - 1)} style={{ width: 52 }} />
        <AppText testID={`cart-line-${line.itemId}-qty`} style={{ minWidth: 28, textAlign: 'center' }}>
          {q}
        </AppText>
        <Button testID={`cart-line-${line.itemId}-plus`} variant="secondary" title="+" disabled={off || q >= maxQty(line)} onPress={() => onQty(q + 1)} style={{ width: 52 }} />
        <View style={{ flex: 1 }} />
        <AppText variant="label">{formatWon(line.lineTotal)}</AppText>
      </View>
      <Button testID={`cart-line-${line.itemId}-remove`} variant="ghost" title={t('cart.remove')} onPress={onRemove} />
    </Card>
  );
}
