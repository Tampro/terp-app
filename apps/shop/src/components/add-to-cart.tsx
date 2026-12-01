import { useT } from '@terp/i18n';
import { AppText, Button, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { useCustomer } from '@/lib/customer';
import { askAgeVerification, isAgeBlocked } from '@/lib/age-verify';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { CartApi, maxQty } from '@/services/order.service';
import type { ItemRow } from '@/services/shop.service';

/**
 * Quantity + "add to cart" on the item page, and the item's N+1 badge (members only: the plus-one list is a customer
 * endpoint). PUT cart/items/{id} SETS the quantity of the line (backend: create or replace), so the stepper starts at 1.
 */
export function AddToCart({ storeId, item }: { storeId: string; item: ItemRow }) {
  const t = useT();
  const theme = useTheme();
  const c = useCustomer();
  const member = c.status === 'member';
  const [qty, setQty] = useState(1);
  const [msg, setMsg] = useState<{ ok: boolean; text: string }>();
  const promos = useLoad(() => (member ? CartApi.plusOne(storeId).catch(() => []) : Promise.resolve([])), [member, storeId]);
  const promo = (promos.data ?? []).find((p) => item.itemId && p.itemIds?.includes(item.itemId));
  const max = maxQty(item);

  async function add() {
    setMsg(undefined);
    if (!member) return router.push(c.status === 'needsJoin' ? '/join' : '/account');
    try {
      await CartApi.setQty(storeId, item.itemId ?? '', qty);
      setMsg({ ok: true, text: t('cart.added') });
    } catch (e) {
      // 19+ item, customer not verified yet: offer the verification, then add again
      if (isAgeBlocked(e)) askAgeVerification(t, errorText(e, t), add);
      else setMsg({ ok: false, text: errorText(e, t) });
    }
  }

  if (item.soldOut) return null;
  return (
    <View style={{ gap: 8 }} testID="add-to-cart">
      {promo && (
        <AppText testID="item-plus-one" color={theme.colors.primary} variant="label">
          {t('cart.plusOne', { n: promo.buyQty ?? 0 })} · {promo.name}
        </AppText>
      )}
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
        <Button testID="item-qty-minus" variant="secondary" title="−" disabled={qty <= 1} onPress={() => setQty((q) => Math.max(1, q - 1))} style={{ width: 52 }} />
        <AppText testID="item-qty" style={{ minWidth: 28, textAlign: 'center' }}>
          {qty}
        </AppText>
        <Button testID="item-qty-plus" variant="secondary" title="+" disabled={qty >= max} onPress={() => setQty((q) => Math.min(max, q + 1))} style={{ width: 52 }} />
        <Button testID="item-add" title={t('cart.add')} onPress={add} style={{ flex: 1 }} />
      </View>
      {msg && (
        <AppText testID="item-add-msg" color={msg.ok ? theme.colors.success : theme.colors.danger}>
          {msg.text}
        </AppText>
      )}
    </View>
  );
}
