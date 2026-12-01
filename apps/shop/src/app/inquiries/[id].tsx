import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { Image } from 'expo-image';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Alert, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { InquiryApi } from '@/services/feedback.service';

/** C-13 my question: text, photos (signed links), the answer; delete only while OPEN (INQ_002). */
export default function InquiryDetail() {
  return (
    <MemberGate>
      <DetailScreen />
    </MemberGate>
  );
}

function DetailScreen() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const { id: raw } = useLocalSearchParams<{ id?: string }>();
  const id = typeof raw === 'string' ? raw : '';
  const q = useLoad(() => InquiryApi.get(id), [id]);
  const [error, setError] = useState('');

  if (q.loading) return <Loading />;
  if (q.error || !q.data)
    return <ErrorView message={errorText(q.error, t)} onRetry={q.reload} retryLabel={t('state.retry')} testID="inquiry-error" />;
  const d = q.data;
  const date = (s?: string | null) => (s ? new Date(s).toLocaleString(lang) : '');

  function remove() {
    Alert.alert(t('common.delete'), t('iq.deleteConfirm'), [
      { text: t('common.cancel'), style: 'cancel' },
      {
        text: t('common.delete'),
        style: 'destructive',
        onPress: async () => {
          setError('');
          try {
            await InquiryApi.remove(id);
            router.back();
          } catch (e) {
            setError(errorText(e, t));
          }
        },
      },
    ]);
  }

  return (
    <Screen scroll testID="inquiry-detail">
      <Stack.Screen options={{ title: t(d.kind === 'PRODUCT' ? 'iq.kind.PRODUCT' : 'iq.kind.ONE_TO_ONE') }} />
      <Card>
        <AppText variant="subtitle">{d.kind === 'PRODUCT' ? (d.itemName ?? '-') : (d.title ?? '-')}</AppText>
        <AppText variant="caption" muted>
          {[
            d.category ? t(`iq.cat.${d.category}` as TranslationKey) : null,
            d.orderNo,
            d.secret ? t('iq.secret') : null,
            date(d.createdDate),
          ]
            .filter(Boolean)
            .join(' · ')}
        </AppText>
        <AppText selectable>{d.body ?? ''}</AppText>
        {(d.photos ?? []).length > 0 && (
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
            {(d.photos ?? []).map((ph) =>
              ph.viewUrl ? (
                <Image
                  key={ph.id}
                  testID={`inquiry-photo-${ph.id}`}
                  source={{ uri: ph.viewUrl }}
                  accessibilityLabel={ph.fileName}
                  style={{ width: 96, height: 96, borderRadius: theme.radius.md, backgroundColor: theme.colors.surfaceMuted }}
                  contentFit="cover"
                />
              ) : (
                <AppText key={ph.id} variant="caption" muted>
                  {t('iq.photoUnavailable')}
                </AppText>
              ),
            )}
          </View>
        )}
      </Card>
      {d.status === 'ANSWERED' ? (
        <Card testID="inquiry-answer">
          <AppText variant="label">{t('iq.answer')}</AppText>
          <AppText selectable>{d.answer ?? ''}</AppText>
          <AppText variant="caption" muted>
            {date(d.answeredAt)}
          </AppText>
        </Card>
      ) : (
        <AppText testID="inquiry-waiting" muted>
          {t('iq.waiting')}
        </AppText>
      )}
      {!!error && (
        <AppText testID="inquiry-error-text" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      {d.status === 'OPEN' && <Button testID="inquiry-delete" variant="danger" title={t('common.delete')} onPress={remove} />}
    </Screen>
  );
}
