import { useLanguage, useT } from '@terp/i18n';
import { AppText, EmptyView, ErrorView, Loading, TextField, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { FlatList, Pressable, RefreshControl, View } from 'react-native';

import { colleagues, useColleagueName } from '@/lib/colleagues';
import { useCompanyTimeZone } from '@/lib/company';
import { errorText } from '@/lib/errors';
import { formatInstant } from '@/lib/format';
import { useLoad } from '@/lib/use-load';
import { usePolling } from '@/lib/use-polling';
import { ColleagueApi, MessengerApi, sortConversations, type Colleague, type Conversation } from '@/services/messenger.service';

/** S-14 conversation list (polled every 15 s while shown) + colleague search to start a new chat. */
export default function Chat() {
  const t = useT();
  const theme = useTheme();
  const [keyword, setKeyword] = useState('');
  const list = useLoad(async () => {
    const res = await MessengerApi.conversations(0);
    void colleagues.ensure((res?.content ?? []).map((c) => c.userId));
    return res;
  });
  usePolling(() => list.reload(), 15_000);
  const search = useLoad(async () => {
    if (!keyword.trim()) return null;
    const res = await ColleagueApi.search(keyword);
    colleagues.put(res?.content ?? []);
    return res;
  }, [keyword]);

  if (list.loading) return <Loading />;
  if (list.error && !list.data)
    return list.error.code === 'SUP_028' ? (
      <EmptyView title={t('chat.notAllowed')} testID="chat-not-allowed" />
    ) : (
      <ErrorView message={errorText(list.error, t)} onRetry={list.reload} retryLabel={t('state.retry')} testID="chat-error" />
    );

  const searching = keyword.trim().length > 0;
  const header = (
    <View style={{ marginBottom: 8 }}>
      <TextField testID="chat-search" placeholder={t('chat.search')} value={keyword} onChangeText={setKeyword} autoCapitalize="none" />
    </View>
  );

  if (searching)
    return (
      <FlatList
        testID="chat-colleagues"
        style={{ backgroundColor: theme.colors.background }}
        contentContainerStyle={{ padding: 16, gap: 8, flexGrow: 1 }}
        keyboardShouldPersistTaps="handled"
        data={search.data?.content ?? []}
        keyExtractor={(c, i) => c.id ?? `c${i}`}
        ListHeaderComponent={header}
        ListEmptyComponent={search.loading ? <Loading /> : <EmptyView title={t('chat.noColleagues')} />}
        renderItem={({ item }) => <ColleagueRow c={item} />}
      />
    );

  return (
    <FlatList
      testID="chat-list"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 8, flexGrow: 1 }}
      keyboardShouldPersistTaps="handled"
      data={sortConversations(list.data?.content ?? [])}
      keyExtractor={(c, i) => c.userId ?? `u${i}`}
      ListHeaderComponent={header}
      ListEmptyComponent={<EmptyView title={t('chat.empty')} testID="chat-empty" />}
      refreshControl={<RefreshControl refreshing={list.refreshing} onRefresh={list.reload} tintColor={theme.colors.primary} />}
      renderItem={({ item }) => <ConversationRow c={item} />}
    />
  );
}

function openChat(userId?: string) {
  if (userId) router.push({ pathname: '/chat/[userId]', params: { userId } });
}

function ConversationRow({ c }: { c: Conversation }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const name = useColleagueName(c.userId);
  const last = c.lastMessage;
  const text = last ? last.body || t('chat.attachment') : '';
  const unread = c.unreadCount ?? 0;
  return (
    <Pressable
      testID={`chat-conv-${c.userId}`}
      accessibilityRole="button"
      onPress={() => openChat(c.userId)}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, flexDirection: 'row', gap: 12 }}>
      <View
        style={{ width: 10, height: 10, borderRadius: 5, marginTop: 6, backgroundColor: c.online ? theme.colors.success : theme.colors.border }}
        accessibilityLabel={c.online ? t('chat.online') : undefined}
      />
      <View style={{ flex: 1, gap: 2 }}>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
          <AppText variant={unread > 0 ? 'label' : 'body'} style={{ flexShrink: 1 }}>
            {c.pinned ? '📌 ' : ''}
            {name}
          </AppText>
          {!!last?.createdDate && (
            <AppText variant="caption" muted>
              {formatInstant(last.createdDate, lang, tz)}
            </AppText>
          )}
        </View>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
          <AppText variant="caption" muted numberOfLines={1} style={{ flex: 1 }}>
            {last?.mine ? t('chat.you', { text }) : text}
          </AppText>
          {unread > 0 && (
            <AppText variant="caption" color={theme.colors.primary} testID={`chat-conv-${c.userId}-unread`}>
              {unread > 99 ? '99+' : unread}
            </AppText>
          )}
        </View>
      </View>
    </Pressable>
  );
}

function ColleagueRow({ c }: { c: Colleague }) {
  const theme = useTheme();
  return (
    <Pressable
      testID={`chat-colleague-${c.id}`}
      accessibilityRole="button"
      onPress={() => openChat(c.id)}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface }}>
      <AppText>{c.fullName || c.username || '-'}</AppText>
      {!!c.fullName && !!c.username && (
        <AppText variant="caption" muted>
          {c.username}
        </AppText>
      )}
    </Pressable>
  );
}
