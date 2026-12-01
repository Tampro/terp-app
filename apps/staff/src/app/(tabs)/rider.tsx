import { useLanguage, useT } from '@terp/i18n';
import { AppText, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { Segmented } from '@/components/segmented';
import { useCompanyTimeZone } from '@/lib/company';
import { formatInstant } from '@/lib/format';
import { usePaged } from '@/lib/use-paged';
import { usePolling } from '@/lib/use-polling';
import { RiderApi, STATUS_KEY, type Delivery } from '@/services/rider.service';

type Filter = 'active' | 'DELIVERED' | 'all';

/**
 * S-16 my deliveries (DELIVERY_RIDE). "To do" = ASSIGNED + PICKED_UP: the backend filters one status at a time, so both
 * are read and merged (newest first). Polled every 30 s while shown (new assignments; no push yet).
 */
export default function Rider() {
  const t = useT();
  const [filter, setFilter] = useState<Filter>('active');
  const list = usePaged<Delivery>(async (page) => {
    if (filter !== 'active') return RiderApi.list(page, filter === 'all' ? undefined : filter);
    const [a, b] = await Promise.all([RiderApi.list(page, 'PICKED_UP'), RiderApi.list(page, 'ASSIGNED')]);
    const content = [...(a?.content ?? []), ...(b?.content ?? [])].sort((x, y) => Number(y.id ?? 0) - Number(x.id ?? 0));
    return { content, last: (a?.last ?? true) && (b?.last ?? true) };
  }, [filter]);
  usePolling(() => list.refresh(), 30_000);

  return (
    <PagedList
      testID="rider-list"
      list={list}
      emptyText={t('rider.empty')}
      header={
        <Segmented
          testID="rider-filter"
          value={filter}
          onChange={setFilter}
          options={[
            { key: 'active', label: t('rider.filter.active') },
            { key: 'DELIVERED', label: t('rider.filter.DELIVERED') },
            { key: 'all', label: t('rider.filter.all') },
          ]}
        />
      }
      renderItem={(d) => <DeliveryRow d={d} />}
    />
  );
}

function DeliveryRow({ d }: { d: Delivery }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const color =
    d.status === 'ASSIGNED' ? theme.colors.primary : d.status === 'PICKED_UP' ? theme.colors.warning : d.status === 'CANCELLED' ? theme.colors.danger : theme.colors.textMuted;
  return (
    <Pressable
      testID={`rider-row-${d.id}`}
      accessibilityRole="button"
      onPress={() => d.id && router.push({ pathname: '/rider/[id]', params: { id: d.id } })}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 4 }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label">
          {d.orderNo ?? '-'}
          {d.exchangeId ? ` · ${t('rider.exchange')}` : ''}
        </AppText>
        <AppText variant="caption" color={color}>
          {d.status ? t(STATUS_KEY[d.status]) : '-'}
        </AppText>
      </View>
      <AppText variant="caption" muted>
        {formatInstant(d.pickedUpAt ?? d.assignedAt ?? d.createdDate, lang, tz)}
      </AppText>
    </Pressable>
  );
}
