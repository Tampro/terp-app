// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { useT } from '@terp/i18n';
import { Button, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import type { ReactElement } from 'react';
import { FlatList, RefreshControl } from 'react-native';

import { errorText } from '@/lib/errors';
import type { usePaged } from '@/lib/use-paged';

/**
 * FlatList for a usePaged() list: pull to refresh, "load more", empty state, error with retry. Codes in `noteCodes`
 * (e.g. no employee profile) show `noteText` as a plain note instead of an error.
 */
export function PagedList<T extends { id?: string }>({
  list,
  renderItem,
  emptyText,
  noteCodes = [],
  noteText,
  header,
  testID,
}: {
  list: ReturnType<typeof usePaged<T>>;
  renderItem: (item: T) => ReactElement;
  emptyText: string;
  noteCodes?: string[];
  noteText?: string;
  header?: ReactElement;
  testID?: string;
}) {
  const t = useT();
  const theme = useTheme();
  if (list.loading) return <Loading />;
  if (list.error && list.items.length === 0) {
    if (list.error.code && noteCodes.includes(list.error.code))
      return <EmptyView title={noteText ?? emptyText} testID={testID ? `${testID}-note` : undefined} />;
    return (
      <ErrorView
        message={errorText(list.error, t)}
        onRetry={list.refresh}
        retryLabel={t('state.retry')}
        testID={testID ? `${testID}-error` : undefined}
      />
    );
  }
  return (
    <FlatList
      testID={testID}
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 10, flexGrow: 1 }}
      data={list.items}
      keyExtractor={(x, i) => x.id ?? `i${i}`}
      renderItem={({ item }) => renderItem(item)}
      ListHeaderComponent={header}
      ListEmptyComponent={<EmptyView title={emptyText} testID={testID ? `${testID}-empty` : undefined} />}
      ListFooterComponent={
        list.hasMore ? <Button testID={testID ? `${testID}-more` : undefined} variant="ghost" title={t('inbox.loadMore')} onPress={list.more} /> : undefined
      }
      refreshControl={<RefreshControl refreshing={list.refreshing} onRefresh={list.refresh} tintColor={theme.colors.primary} />}
    />
  );
}
