import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, TextField, useTheme } from '@terp/ui';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';

import { MemberGate } from '@/components/member-gate';
import { StarPicker } from '@/components/stars';
import { errorText } from '@/lib/errors';
import { REVIEW_MAX, ReviewApi, reviewProblem } from '@/services/feedback.service';

type Params = { orderNo?: string; itemId?: string; itemName?: string; id?: string; rating?: string; content?: string };

/**
 * C-13 write a review (params orderNo + itemId from a delivered order) or edit mine (params id + current rating / content;
 * once, within 7 days: REV_005). The backend refuses everything else with its own message.
 */
export default function WriteReview() {
  return (
    <MemberGate>
      <WriteScreen />
    </MemberGate>
  );
}

function WriteScreen() {
  const t = useT();
  const theme = useTheme();
  const p = useLocalSearchParams<Params>();
  const editing = !!p.id;
  const [rating, setRating] = useState(Number(p.rating) || 0);
  const [content, setContent] = useState(typeof p.content === 'string' ? p.content : '');
  const [error, setError] = useState('');

  async function submit() {
    setError('');
    const problem = reviewProblem(rating, content);
    if (problem) return setError(t(problem));
    try {
      const body = { rating, content: content.trim() };
      if (editing) await ReviewApi.edit(String(p.id), body);
      else await ReviewApi.write({ orderNo: String(p.orderNo), itemId: String(p.itemId), ...body });
      router.back();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="review-write">
      <Stack.Screen options={{ title: t(editing ? 'rv.editTitle' : 'rv.writeTitle') }} />
      <Card>
        {!!p.itemName && <AppText variant="subtitle">{p.itemName}</AppText>}
        <StarPicker testID="review-rating" value={rating} onChange={setRating} />
        <AppText variant="caption" muted>
          {t(editing ? 'rv.editRule' : 'rv.writeRule')}
        </AppText>
      </Card>
      <TextField
        testID="review-content"
        label={t('rv.content')}
        value={content}
        onChangeText={setContent}
        maxLength={REVIEW_MAX}
        multiline
        hint={`${content.trim().length}/${REVIEW_MAX}`}
      />
      {!!error && (
        <AppText testID="review-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="review-submit" title={t(editing ? 'common.save' : 'rv.submit')} onPress={submit} />
    </Screen>
  );
}
