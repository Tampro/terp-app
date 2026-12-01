import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, TextField, useTheme } from '@terp/ui';
import { Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { useCompanyTimeZone } from '@/lib/company';
import { errorText } from '@/lib/errors';
import { formatInstant } from '@/lib/format';
import { useLoad } from '@/lib/use-load';
import { htmlToText, TicketApi } from '@/services/ticket.service';

/** S-15 ticket detail: description and replies (oldest first, shown as text), reply box unless CLOSED (SUP_006). */
export default function TicketDetailScreen() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const { id: raw } = useLocalSearchParams<{ id?: string }>();
  const id = typeof raw === 'string' ? raw : '';
  const detail = useLoad(() => TicketApi.get(id), [id]);
  const [text, setText] = useState('');
  const [error, setError] = useState('');

  if (detail.loading) return <Loading />;
  if (detail.error || !detail.data)
    return <ErrorView message={errorText(detail.error, t)} onRetry={detail.reload} retryLabel={t('state.retry')} testID="ticket-error" />;
  const d = detail.data;
  const tk = d.ticket ?? {};
  const closed = tk.status === 'CLOSED';

  async function send() {
    setError('');
    const v = text.trim();
    if (!v) return setError(t('common.required'));
    try {
      await TicketApi.reply(id, v);
      setText('');
      await detail.reload();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="ticket-detail">
      <Stack.Screen options={{ title: tk.ticketNumber ?? '' }} />
      <Card>
        <AppText variant="subtitle">{tk.subject ?? '-'}</AppText>
        <AppText variant="caption" muted>
          {[tk.categoryName, tk.status ? t(`tk.st.${tk.status}` as TranslationKey) : null].filter(Boolean).join(' · ')}
        </AppText>
        <AppText selectable>{htmlToText(d.description)}</AppText>
      </Card>
      {(d.replies ?? []).map((r) => {
        const staff = r.senderType === 'STAFF';
        return (
          <View key={r.id} style={{ alignItems: staff ? 'flex-start' : 'flex-end' }} testID={`ticket-reply-${r.id}`}>
            <View style={{ maxWidth: '88%', padding: 10, borderRadius: theme.radius.lg, backgroundColor: staff ? theme.colors.surface : theme.colors.surfaceMuted }}>
              <AppText variant="label">{staff ? (r.senderName ?? t('tk.staff')) : (r.senderName ?? '')}</AppText>
              <AppText selectable>{htmlToText(r.description)}</AppText>
              <AppText variant="caption" muted>
                {formatInstant(r.createdDate, lang, tz)}
              </AppText>
            </View>
          </View>
        );
      })}
      {closed ? (
        <AppText muted testID="ticket-closed">
          {t('tk.closedNoReply')}
        </AppText>
      ) : (
        <>
          <TextField testID="ticket-input" label={t('tk.reply')} value={text} onChangeText={setText} multiline error={error || undefined} />
          <Button testID="ticket-send" title={t('tk.send')} onPress={send} disabled={!text.trim()} />
        </>
      )}
    </Screen>
  );
}
