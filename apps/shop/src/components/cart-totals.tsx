import { useT } from '@terp/i18n';
import { AppText, Card, useTheme } from '@terp/ui';
import { View } from 'react-native';

import { formatWon } from '@/lib/money';
import type { Cart } from '@/services/order.service';

const num = (v: unknown) => Number(v ?? 0) || 0;

/** Totals in the backend's order: items − N+1 − coupon − points + delivery (free from the threshold) + bag = total. */
export function CartTotals({ cart }: { cart: Cart }) {
  const t = useT();
  const theme = useTheme();
  const row = (label: string, value: string, testID?: string, color?: string) => (
    <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
      <AppText muted>{label}</AppText>
      <AppText testID={testID} color={color}>
        {value}
      </AppText>
    </View>
  );
  return (
    <Card testID="cart-totals">
      {row(t('cart.subtotal'), formatWon(cart.subtotal))}
      {num(cart.promoDiscount) > 0 && row(t('cart.promo'), `−${formatWon(cart.promoDiscount)}`, 'cart-promo', theme.colors.success)}
      {num(cart.discount) > 0 && row(t('cart.coupon'), `−${formatWon(cart.discount)}`, 'cart-coupon', theme.colors.success)}
      {num(cart.pointsUsed) > 0 && row(t('cart.points'), `−${formatWon(cart.pointsUsed)}`, 'cart-points', theme.colors.success)}
      {row(t('cart.delivery'), num(cart.deliveryFee) === 0 ? t('cart.free') : formatWon(cart.deliveryFee), 'cart-delivery')}
      {cart.bagRequested && row(t('cart.bagFee'), formatWon(cart.bagFee))}
      <View style={{ height: 1, backgroundColor: theme.colors.border, marginVertical: 4 }} />
      <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
        <AppText variant="subtitle">{t('cart.total')}</AppText>
        <AppText variant="subtitle" testID="cart-total">
          {formatWon(cart.total)}
        </AppText>
      </View>
      {num(cart.freeDeliveryThreshold) > 0 && (
        <AppText variant="caption" muted>
          {t('cart.freeFrom', { amount: formatWon(cart.freeDeliveryThreshold) })}
        </AppText>
      )}
      {cart.minimumReached === false && (
        <AppText variant="caption" color={theme.colors.warning} testID="cart-minimum">
          {t('cart.minimum', { amount: formatWon(cart.minOrderAmount) })}
        </AppText>
      )}
    </Card>
  );
}
