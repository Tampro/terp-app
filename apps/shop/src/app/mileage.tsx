import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { FlatList, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { AftersaleApi, type MileageAccount } from '@/services/aftersale.service';

type Entry = NonNullable<MileageAccount['entries']>[number];

/** C-14 points: balance, expiring within 30 days, history (pages of 20, merged by id). 1 point = 1 won. */
export default function Mileage() {
  return (
    <MemberGate>
      <MileageScreen />
    </MemberGate>
  );
}

function MileageScreen() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const first = useLoad(() => AftersaleApi.mileage(0));
  const [more, setMore] = useState<Entry[]>([]);
  const [page, setPage] = useState(0);
  if (first.loading) return <Loading />;
  if (first.error || !first.data) return <ErrorView message={errorText(first.error, t)} onRetry={first.reload} retryLabel={t('state.retry')} />;
  const acc = first.data;
  const seen = new Set((acc.entries ?? []).map((e) => e.id));
  const entries = [...(acc.entries ?? []), ...more.filter((e) => !seen.has(e.id))];
  const hasMore = entries.length < (acc.totalEntries ?? 0);

  async function loadMore() {
    const next = await AftersaleApi.mileage(page + 1);
    setMore((m) => [...m, ...(next?.entries ?? [])]);
    setPage((p) => p + 1);
  }

  return (
    <>
      <Stack.Screen options={{ title: t('mil.title') }} />
      <FlatList
        testID="mileage"
        style={{ backgroundColor: theme.colors.background }}
        contentContainerStyle={{ padding: 16, gap: 8, flexGrow: 1 }}
        data={entries}
        keyExtractor={(e, i) => e.id ?? `e${i}`}
        ListHeaderComponent={
          <Card style={{ marginBottom: 8 }}>
            <AppText variant="title" testID="mileage-balance">
              {t('mil.balance', { n: (acc.balance ?? 0).toLocaleString('en-US') })}
            </AppText>
            {(acc.expiringSoon ?? 0) > 0 && (
              <AppText color={theme.colors.warning} testID="mileage-expiring">
                {t('mil.expiring', { n: (acc.expiringSoon ?? 0).toLocaleString('en-US') })}
              </AppText>
            )}
          </Card>
        }
        ListEmptyComponent={<EmptyView title={t('mil.empty')} />}
        ListFooterComponent={hasMore ? <Button variant="ghost" title={t('inbox.loadMore')} onPress={loadMore} /> : undefined}
        renderItem={({ item: e }) => (
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface }}>
            <View style={{ flex: 1 }}>
              <AppText>{e.type ? t(`mil.t.${e.type}` as TranslationKey) : '-'}</AppText>
              <AppText variant="caption" muted>
                {[e.orderNo, e.createdDate ? new Date(e.createdDate).toLocaleDateString(lang) : null].filter(Boolean).join(' · ')}
              </AppText>
            </View>
            <AppText color={(e.points ?? 0) >= 0 ? theme.colors.success : theme.colors.danger}>
              {(e.points ?? 0) > 0 ? '+' : ''}
              {(e.points ?? 0).toLocaleString('en-US')}
            </AppText>
          </View>
        )}
      />
    </>
  );
}
