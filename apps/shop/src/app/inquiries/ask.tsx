import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, Screen, TextField, useTheme } from '@terp/ui';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { Switch, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { errorText } from '@/lib/errors';
import {
  CATEGORIES,
  InquiryApi,
  PRODUCT_QUESTION_MAX,
  QUESTION_MAX,
  TITLE_MAX,
  type AskForm,
  type InquiryCategory,
} from '@/services/feedback.service';

type Params = { storeId?: string; itemId?: string; itemName?: string; orderNo?: string };

/**
 * C-13 ask a question. With storeId + itemId (from an item page) = PRODUCT question (public with a masked name, body
 * ≤ 1000, "secret" hides the text). Otherwise a private 1:1 question: category + title, optionally about an order
 * (orderNo param from an order detail). Photos are added on the question's detail right after it is sent.
 */
export default function Ask() {
  return (
    <MemberGate>
      <AskScreen />
    </MemberGate>
  );
}

function AskScreen() {
  const t = useT();
  const theme = useTheme();
  const p = useLocalSearchParams<Params>();
  const product = !!(p.storeId && p.itemId);
  const [category, setCategory] = useState<InquiryCategory | null>(p.orderNo ? 'ORDER' : null);
  const [title, setTitle] = useState('');
  const [body, setBody] = useState('');
  const [secret, setSecret] = useState(false);
  const [error, setError] = useState('');

  async function submit() {
    setError('');
    if (!body.trim() || (!product && (!category || !title.trim()))) return setError(t('iq.fillAll'));
    const form: AskForm = product
      ? { kind: 'PRODUCT', storeId: String(p.storeId), itemId: String(p.itemId), body: body.trim(), secret }
      : { kind: 'ONE_TO_ONE', category: category as InquiryCategory, title: title.trim(), body: body.trim(), orderNo: p.orderNo || undefined };
    try {
      const created = await InquiryApi.ask(form);
      // a 1:1 question opens its detail, where photos can be attached (product questions take none here)
      if (!product && created?.id) router.replace({ pathname: '/inquiries/[id]', params: { id: created.id } });
      else router.back();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="ask">
      <Stack.Screen options={{ title: t(product ? 'iq.askProduct' : 'iq.askOneToOne') }} />
      <Card>
        {product ? (
          <>
            {!!p.itemName && <AppText variant="subtitle">{p.itemName}</AppText>}
            <AppText variant="caption" muted>
              {t('iq.productRule')}
            </AppText>
          </>
        ) : (
          <>
            {!!p.orderNo && <AppText variant="label">{t('iq.aboutOrder', { no: p.orderNo })}</AppText>}
            <AppText variant="label">{t('iq.category')}</AppText>
            <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
              {CATEGORIES.map((c) => (
                <Button
                  key={c}
                  testID={`ask-cat-${c}`}
                  title={t(`iq.cat.${c}` as TranslationKey)}
                  variant={c === category ? 'primary' : 'secondary'}
                  accessibilityState={{ selected: c === category }}
                  onPress={() => setCategory(c)}
                />
              ))}
            </View>
          </>
        )}
      </Card>
      {!product && <TextField testID="ask-title" label={t('iq.titleLabel')} value={title} onChangeText={setTitle} maxLength={TITLE_MAX} />}
      <TextField
        testID="ask-body"
        label={t('iq.body')}
        value={body}
        onChangeText={setBody}
        maxLength={product ? PRODUCT_QUESTION_MAX : QUESTION_MAX}
        multiline
      />
      {product && (
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
          <AppText>{t('iq.secret')}</AppText>
          <Switch testID="ask-secret" value={secret} onValueChange={setSecret} accessibilityLabel={t('iq.secret')} />
        </View>
      )}
      {!!error && (
        <AppText testID="ask-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="ask-submit" title={t('iq.send')} onPress={submit} />
    </Screen>
  );
}
