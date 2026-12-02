import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { Image } from 'expo-image';
import * as ImagePicker from 'expo-image-picker';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Alert, Pressable, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { InquiryApi, MAX_PHOTOS, photoFile } from '@/services/feedback.service';

/**
 * C-13 my question: text, photos (signed links), the answer; delete only while OPEN (INQ_002). A 1:1 question takes up
 * to 5 photos while OPEN (brief 34 B): picked from the library, checked here (type / 10 MB), uploaded one by one.
 */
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
  const [uploading, setUploading] = useState(false);

  if (q.loading) return <Loading />;
  if (q.error || !q.data)
    return <ErrorView message={errorText(q.error, t)} onRetry={q.reload} retryLabel={t('state.retry')} testID="inquiry-error" />;
  const d = q.data;
  const photos = d.photos ?? [];
  const canPhoto = d.status === 'OPEN' && d.kind === 'ONE_TO_ONE';
  const left = MAX_PHOTOS - photos.length;

  async function addPhotos() {
    setError('');
    const res = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], allowsMultipleSelection: true, selectionLimit: left, quality: 0.8 });
    if (res.canceled || !res.assets?.length) return;
    setUploading(true);
    try {
      for (const a of res.assets.slice(0, left)) {
        const f = photoFile(a);
        if (typeof f === 'string') {
          setError(t(f));
          continue;
        }
        await InquiryApi.attach(id, f);
      }
    } catch (e) {
      setError(errorText(e, t));
    } finally {
      setUploading(false);
      await q.reload();
    }
  }

  async function removePhoto(photoId: string) {
    setError('');
    try {
      await InquiryApi.detach(id, photoId);
      await q.reload();
    } catch (e) {
      setError(errorText(e, t));
    }
  }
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
        {photos.length > 0 && (
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
            {photos.map((ph) => (
              <View key={ph.id} style={{ gap: 4, alignItems: 'center' }}>
                {ph.viewUrl ? (
                  <Image
                    testID={`inquiry-photo-${ph.id}`}
                    source={{ uri: ph.viewUrl }}
                    accessibilityLabel={ph.fileName}
                    style={{ width: 96, height: 96, borderRadius: theme.radius.md, backgroundColor: theme.colors.surfaceMuted }}
                    contentFit="cover"
                  />
                ) : (
                  <AppText variant="caption" muted>
                    {t('iq.photoUnavailable')}
                  </AppText>
                )}
                {canPhoto && !!ph.id && (
                  <Pressable
                    testID={`inquiry-photo-${ph.id}-remove`}
                    accessibilityRole="button"
                    accessibilityLabel={t('iq.photoRemove')}
                    hitSlop={8}
                    onPress={() => removePhoto(String(ph.id))}>
                    <AppText variant="caption" color={theme.colors.danger}>
                      {t('iq.photoRemove')}
                    </AppText>
                  </Pressable>
                )}
              </View>
            ))}
          </View>
        )}
        {canPhoto &&
          (left > 0 ? (
            <Button
              testID="inquiry-add-photos"
              variant="secondary"
              title={uploading ? t('iq.photoUploading') : t('iq.photoAdd', { n: left })}
              disabled={uploading}
              onPress={addPhotos}
            />
          ) : (
            <AppText testID="inquiry-photos-full" variant="caption" muted>
              {t('iq.photoFull', { n: MAX_PHOTOS })}
            </AppText>
          ))}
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
