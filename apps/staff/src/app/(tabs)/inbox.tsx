import { useLanguage, useT } from '@terp/i18n';
import { AppText, Button, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import { useCallback, useEffect, useRef, useState } from 'react';
import { FlatList, Pressable, RefreshControl, View } from 'react-native';

import { errorText } from '@/lib/errors';
import { ApiError } from '@/lib/api';
import { useCompanyTimeZone } from '@/lib/company';
import { formatInstant } from '@/lib/format';
import { unread } from '@/lib/unread';
import { FeedApi, type FeedItem } from '@/services/staff.service';

/**
 * Notification inbox (S-09a): pages of 20, newest first, "unread only" filter, tap = mark read, "mark all as read".
 * Pages are merged by id (no duplicate when an item moves between pages) and a stale answer is dropped (rule #3).
 */
export default function Inbox() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const [unreadOnly, setUnreadOnly] = useState(false);
  const [items, setItems] = useState<FeedItem[]>([]);
  const [page, setPage] = useState(0);
  const [last, setLast] = useState(true);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState<ApiError>();
  const [actionError, setActionError] = useState('');
  const call = useRef(0);

  const load = useCallback(
    async (p: number, mode: 'first' | 'refresh' | 'more') => {
      const id = ++call.current;
      if (mode === 'first') setLoading(true);
      if (mode === 'refresh') setRefreshing(true);
      try {
        const res = await FeedApi.list(p, unreadOnly);
        if (id !== call.current) return;
        const rows = res?.content ?? [];
        setItems((prev) => {
          if (p === 0) return rows;
          const seen = new Set(prev.map((x) => x.id));
          return [...prev, ...rows.filter((x) => !seen.has(x.id))];
        });
        setPage(p);
        setLast(res?.last ?? true);
        setError(undefined);
      } catch (e) {
        if (id === call.current) setError(e instanceof ApiError ? e : new ApiError(0, 'UNKNOWN', String(e)));
      } finally {
        if (id === call.current) {
          setLoading(false);
          setRefreshing(false);
        }
      }
    },
    [unreadOnly],
  );

  useEffect(() => {
    // first page from a microtask: no synchronous setState inside the effect body
    void Promise.resolve().then(() => load(0, 'first'));
  }, [load]);

  async function open(item: FeedItem) {
    if (!item.id || item.read) return;
    setItems((prev) => prev.map((x) => (x.id === item.id ? { ...x, read: true } : x)));
    unread.set(unread.get() - 1);
    try {
      await FeedApi.read(item.id);
    } catch {
      // not fatal: the list and the badge are re-read below / on the next refresh
    } finally {
      unread.refresh();
    }
    // TODO(assumption): linkType / linkId routing to a screen comes with the screens that exist (M2); now: mark read only.
  }

  async function readAll() {
    setActionError('');
    try {
      await FeedApi.readAll();
      unread.set(0);
      await load(0, 'refresh');
    } catch (e) {
      setActionError(errorText(e, t));
    }
  }

  if (loading) return <Loading />;
  if (error && items.length === 0)
    return error.code === 'NTF_007' ? (
      <EmptyView title={t('inbox.noCompany')} testID="inbox-no-company" />
    ) : (
      <ErrorView message={errorText(error, t)} onRetry={() => load(0, 'first')} retryLabel={t('state.retry')} testID="inbox-error" />
    );

  return (
    <FlatList
      testID="inbox-list"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 8, flexGrow: 1 }}
      data={items}
      keyExtractor={(x, i) => x.id ?? `i${i}`}
      refreshControl={<RefreshControl refreshing={refreshing} onRefresh={() => load(0, 'refresh')} tintColor={theme.colors.primary} />}
      ListHeaderComponent={
        <View style={{ gap: 8, marginBottom: 8 }}>
          <View style={{ flexDirection: 'row', gap: 8 }}>
          <Button
            testID="inbox-filter"
            variant="secondary"
            title={unreadOnly ? t('inbox.all') : t('inbox.unreadOnly')}
            onPress={() => setUnreadOnly((v) => !v)}
            style={{ flex: 1 }}
          />
          <Button testID="inbox-read-all" variant="secondary" title={t('inbox.readAll')} onPress={readAll} style={{ flex: 1 }} />
          </View>
          {!!(actionError || error) && (
            <AppText testID="inbox-action-error" color={theme.colors.danger}>
              {actionError || errorText(error, t)}
            </AppText>
          )}
        </View>
      }
      ListEmptyComponent={<EmptyView title={t('inbox.empty')} testID="inbox-empty" />}
      ListFooterComponent={
        !last ? (
          <Button testID="inbox-more" variant="ghost" title={t('inbox.loadMore')} onPress={() => load(page + 1, 'more')} />
        ) : undefined
      }
      renderItem={({ item }) => (
        <Pressable
          testID={`inbox-item-${item.id}`}
          accessibilityRole="button"
          accessibilityState={{ selected: !item.read }}
          onPress={() => open(item)}
          style={{
            padding: 12,
            borderRadius: theme.radius.md,
            backgroundColor: item.read ? theme.colors.surface : theme.colors.surfaceMuted,
            borderLeftWidth: 3,
            borderLeftColor: item.read ? 'transparent' : theme.colors.primary,
            gap: 4,
          }}>
          <AppText variant={item.read ? 'body' : 'label'}>{item.title ?? item.eventType ?? '-'}</AppText>
          <AppText variant="caption" muted>
            {formatInstant(item.createdAt, lang, tz)}
          </AppText>
        </Pressable>
      )}
    />
  );
}
