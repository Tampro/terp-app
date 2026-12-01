import { useLanguage, useT } from '@terp/i18n';
import { AppText, useTheme } from '@terp/ui';
import { router, Stack } from 'expo-router';
import { Pressable, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { PagedList } from '@/components/paged-list';
import { ORDER_STATUS_KEY, statusColor } from '@/lib/order-status';
import { formatWon } from '@/lib/money';
import { usePaged } from '@/lib/use-paged';
import { OrderApi, type Order } from '@/services/order.service';

/** C-11 my orders, newest first. */
export default function Orders() {
  return (
    <MemberGate>
      <OrdersList />
    </MemberGate>
  );
}

function OrdersList() {
  const t = useT();
  const list = usePaged<Order & { id?: string }>(async (page) => {
    const res = await OrderApi.list(page);
    return { ...res, content: (res?.content ?? []).map((o) => ({ ...o, id: o.orderNo })) };
  });
  return (
    <>
      <Stack.Screen options={{ title: t('ord.title') }} />
      <PagedList testID="orders" list={list} emptyText={t('ord.empty')} renderItem={(o) => <OrderRow o={o} />} />
    </>
  );
}

function OrderRow({ o }: { o: Order }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  return (
    <Pressable
      testID={`order-${o.orderNo}`}
      accessibilityRole="button"
      onPress={() => o.orderNo && router.push({ pathname: '/orders/[orderNo]', params: { orderNo: o.orderNo } })}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 4 }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
        <AppText variant="label">{o.orderNo ?? '-'}</AppText>
        <AppText variant="caption" color={statusColor(o.status, theme)}>
          {o.status ? t(ORDER_STATUS_KEY[o.status]) : '-'}
        </AppText>
      </View>
      <AppText variant="caption" muted>
        {[o.storeName, o.createdDate ? new Date(o.createdDate).toLocaleString(lang) : null].filter(Boolean).join(' · ')}
      </AppText>
      <AppText>{formatWon(o.total)}</AppText>
    </Pressable>
  );
}
