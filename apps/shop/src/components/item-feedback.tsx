import { useT } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { router, useFocusEffect } from 'expo-router';
import { useCallback } from 'react';
import { View } from 'react-native';

import { ReviewRow } from '@/components/review-row';
import { Stars } from '@/components/stars';
import { useCustomer } from '@/lib/customer';
import { useLoad } from '@/lib/use-load';
import { InquiryApi, ReviewApi } from '@/services/feedback.service';

const PREVIEW = 3;

/**
 * C-13 on the item page: rating summary + the newest reviews, and the product questions with "ask". Both lists need a
 * shop member (backend ORD_001), so a guest / non-member sees only a hint.
 */
export function ItemFeedback({ storeId, itemId, itemName }: { storeId: string; itemId: string; itemName?: string }) {
  const t = useT();
  const c = useCustomer();
  if (c.status !== 'member')
    return (
      <Card style={{ marginHorizontal: 16, marginBottom: 16 }} testID="item-feedback-guest">
        <AppText variant="caption" muted>
          {t('rv.membersOnly')}
        </AppText>
      </Card>
    );
  return <MemberFeedback storeId={storeId} itemId={itemId} itemName={itemName} />;
}

function MemberFeedback({ storeId, itemId, itemName }: { storeId: string; itemId: string; itemName?: string }) {
  const t = useT();
  const theme = useTheme();
  const data = useLoad(async () => {
    const [reviews, questions] = await Promise.all([ReviewApi.forItem(itemId, 0, 'NEWEST', PREVIEW), InquiryApi.questions(itemId, 0, PREVIEW)]);
    return { reviews, questions };
  }, [itemId]);
  const reload = data.reload;
  // a question asked on the next screen shows when coming back
  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );
  if (data.loading || data.error) return null;
  const s = data.data?.reviews.summary;
  const reviews = data.data?.reviews.reviews?.content ?? [];
  const questions = data.data?.questions.content ?? [];
  const count = s?.count ?? 0;

  return (
    <View style={{ marginHorizontal: 16, marginBottom: 16, gap: 10 }} testID="item-feedback">
      <Card>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
          <AppText variant="label">{t('rv.title')}</AppText>
          {count > 0 && (
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
              <Stars value={Number(s?.average ?? 0)} />
              <AppText testID="item-rating">{t('rv.summary', { avg: Number(s?.average ?? 0).toFixed(1), n: count })}</AppText>
            </View>
          )}
        </View>
        {count === 0 && (
          <AppText variant="caption" muted testID="item-no-reviews">
            {t('rv.empty')}
          </AppText>
        )}
      </Card>
      {reviews.map((r) => (
        <ReviewRow key={r.id} r={r} />
      ))}
      {count > reviews.length && (
        <Button
          testID="item-reviews-all"
          variant="ghost"
          title={t('rv.all', { n: count })}
          onPress={() => router.push({ pathname: '/reviews/item', params: { itemId, name: itemName ?? '' } })}
        />
      )}

      <Card>
        <AppText variant="label">{t('iq.productQuestions')}</AppText>
        {questions.length === 0 && (
          <AppText variant="caption" muted>
            {t('iq.noQuestions')}
          </AppText>
        )}
        {questions.map((q) => (
          <View key={q.id} testID={`question-${q.id}`} style={{ gap: 2, paddingVertical: 4 }}>
            <AppText variant="caption" muted>
              {[q.authorName, q.status === 'ANSWERED' ? t('iq.st.ANSWERED') : t('iq.st.OPEN')].filter(Boolean).join(' · ')}
            </AppText>
            <AppText>{q.body ?? t('iq.secretHidden')}</AppText>
            {!!q.answer && <AppText color={theme.colors.primary}>↳ {q.answer}</AppText>}
          </View>
        ))}
        <Button
          testID="item-ask"
          variant="secondary"
          title={t('iq.askProduct')}
          onPress={() => router.push({ pathname: '/inquiries/ask', params: { storeId, itemId, itemName: itemName ?? '' } })}
        />
      </Card>
    </View>
  );
}
