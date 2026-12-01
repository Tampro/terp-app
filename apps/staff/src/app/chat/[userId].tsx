import { useLanguage, useT } from '@terp/i18n';
import { AppText, Button, ErrorView, Loading, TextField, useTheme } from '@terp/ui';
import { Stack, useLocalSearchParams } from 'expo-router';
import { useCallback, useRef, useState } from 'react';
import { FlatList, KeyboardAvoidingView, Platform, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { useColleagueName } from '@/lib/colleagues';
import { useCompanyTimeZone } from '@/lib/company';
import { errorText } from '@/lib/errors';
import { formatInstant } from '@/lib/format';
import { usePolling } from '@/lib/use-polling';
import { ApiError } from '@/lib/api';
import { MESSAGE_MAX, MessengerApi, type Message } from '@/services/messenger.service';

/**
 * S-14 one-to-one chat. Newest page polled every 5 s while open and merged by id; "older messages" loads the next page;
 * incoming unread messages are marked read; presence heartbeat every 60 s. Messages cannot be deleted (backend).
 */
export default function ChatScreen() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const insets = useSafeAreaInsets();
  const { userId: raw } = useLocalSearchParams<{ userId?: string }>();
  const userId = typeof raw === 'string' ? raw : '';
  const name = useColleagueName(userId);
  const [messages, setMessages] = useState<Message[]>([]);
  const [olderPage, setOlderPage] = useState(1);
  const [hasOlder, setHasOlder] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<ApiError>();
  const [text, setText] = useState('');
  const [sendError, setSendError] = useState('');
  const marking = useRef(false);

  /** newest first, unique by id */
  const merge = useCallback((rows: Message[]) => {
    setMessages((prev) => {
      const byId = new Map(prev.map((m) => [m.id, m]));
      for (const m of rows) byId.set(m.id, { ...byId.get(m.id), ...m });
      return [...byId.values()].sort((a, b) => (b.createdDate ?? '').localeCompare(a.createdDate ?? ''));
    });
  }, []);

  const refresh = useCallback(async () => {
    if (!userId) return;
    try {
      const res = await MessengerApi.messages(userId, 0);
      const rows = res?.content ?? [];
      merge(rows);
      setHasOlder((h) => h || !(res?.last ?? true));
      setError(undefined);
      if (rows.some((m) => !m.mine && !m.seen) && !marking.current) {
        marking.current = true;
        MessengerApi.markRead(userId)
          .catch(() => {})
          .finally(() => (marking.current = false));
      }
    } catch (e) {
      setError(e instanceof ApiError ? e : new ApiError(0, 'UNKNOWN', String(e)));
    } finally {
      setLoading(false);
    }
  }, [userId, merge]);

  usePolling(refresh, 5_000, !!userId);
  usePolling(() => MessengerApi.presence(), 60_000, !!userId);

  async function older() {
    try {
      const res = await MessengerApi.messages(userId, olderPage);
      merge(res?.content ?? []);
      setOlderPage((p) => p + 1);
      setHasOlder(!(res?.last ?? true));
    } catch (e) {
      setSendError(errorText(e, t));
    }
  }

  async function send() {
    const body = text.trim();
    setSendError('');
    if (!body) return;
    if (body.length > MESSAGE_MAX) return setSendError(t('chat.tooLong', { n: MESSAGE_MAX }));
    try {
      const m = await MessengerApi.send(userId, body);
      setText('');
      merge([m]);
    } catch (e) {
      setSendError(errorText(e, t));
    }
  }

  if (loading) return <Loading />;
  if (error && messages.length === 0)
    return <ErrorView message={errorText(error, t)} onRetry={refresh} retryLabel={t('state.retry')} testID="chat-msg-error" />;

  return (
    <KeyboardAvoidingView style={{ flex: 1, backgroundColor: theme.colors.background }} behavior={Platform.OS === 'ios' ? 'padding' : undefined} keyboardVerticalOffset={90}>
      <Stack.Screen options={{ title: name }} />
      <FlatList
        testID="chat-messages"
        inverted
        style={{ flex: 1 }}
        contentContainerStyle={{ padding: 12, gap: 6 }}
        data={messages}
        keyExtractor={(m, i) => m.id ?? `m${i}`}
        ListFooterComponent={hasOlder ? <Button testID="chat-older" variant="ghost" title={t('chat.older')} onPress={older} /> : undefined}
        renderItem={({ item: m, index }) => (
          <View style={{ alignItems: m.mine ? 'flex-end' : 'flex-start' }} testID={`chat-msg-${m.id}`}>
            <View
              style={{
                maxWidth: '80%',
                padding: 10,
                borderRadius: theme.radius.lg,
                backgroundColor: m.mine ? theme.colors.primary : theme.colors.surface,
              }}>
              <AppText color={m.mine ? theme.colors.onPrimary : undefined} selectable>
                {m.body || `📎 ${m.attachmentName ?? t('chat.attachment')}`}
              </AppText>
            </View>
            <AppText variant="caption" muted>
              {formatInstant(m.createdDate, lang, tz)}
              {m.mine && index === 0 && m.seen ? ` · ${t('chat.seen')}` : ''}
            </AppText>
          </View>
        )}
      />
      {!!sendError && (
        <AppText testID="chat-send-error" color={theme.colors.danger} style={{ paddingHorizontal: 12 }}>
          {sendError}
        </AppText>
      )}
      {/* bottom inset: keep the input above the Android gesture bar / iOS home indicator */}
      <View style={{ flexDirection: 'row', gap: 8, padding: 12, paddingBottom: 12 + insets.bottom, alignItems: 'flex-end', backgroundColor: theme.colors.surface }}>
        <View style={{ flex: 1 }}>
          <TextField testID="chat-input" placeholder={t('chat.placeholder')} value={text} onChangeText={setText} multiline maxLength={MESSAGE_MAX} />
        </View>
        <Button testID="chat-send" title={t('chat.send')} onPress={send} disabled={!text.trim()} />
      </View>
    </KeyboardAvoidingView>
  );
}
