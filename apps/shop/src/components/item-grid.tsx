import { useT } from '@terp/i18n';
import { Button, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import type { ReactElement } from 'react';
import { FlatList, RefreshControl, useWindowDimensions } from 'react-native';

import { errorText } from '@/lib/errors';
import type { usePaged } from '@/lib/use-paged';
import type { ItemRow } from '@/services/shop.service';

import { ItemCard } from './item-card';

type Row = ItemRow & { id?: string };

/** Two-column item grid on a usePaged() list (rows keyed by itemId mapped to id). */
export function ItemGrid({ list, header, testID }: { list: ReturnType<typeof usePaged<Row>>; header?: ReactElement; testID?: string }) {
  const t = useT();
  const theme = useTheme();
  const { width } = useWindowDimensions();
  const cardWidth = (width - 16 * 2 - 12) / 2;
  if (list.loading) return <Loading />;
  if (list.error && list.items.length === 0)
    return <ErrorView message={errorText(list.error, t)} onRetry={list.refresh} retryLabel={t('state.retry')} testID={testID ? `${testID}-error` : undefined} />;
  return (
    <FlatList
      testID={testID}
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 16, flexGrow: 1 }}
      columnWrapperStyle={{ gap: 12 }}
      numColumns={2}
      data={list.items}
      keyExtractor={(x, i) => x.id ?? `i${i}`}
      ListHeaderComponent={header}
      ListEmptyComponent={<EmptyView title={t('shop.noItems')} testID={testID ? `${testID}-empty` : undefined} />}
      ListFooterComponent={list.hasMore ? <Button variant="ghost" title={t('inbox.loadMore')} onPress={list.more} /> : undefined}
      refreshControl={<RefreshControl refreshing={list.refreshing} onRefresh={list.refresh} tintColor={theme.colors.primary} />}
      renderItem={({ item }) => <ItemCard item={item} width={cardWidth} />}
    />
  );
}

/** Item pages carry itemId; the shared paged hook merges by `id`. */
export const withIds = (rows: ItemRow[] = []): Row[] => rows.map((r) => ({ ...r, id: r.itemId }));
