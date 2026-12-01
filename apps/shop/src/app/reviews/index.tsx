import { useT } from '@terp/i18n';
import { AppText, Button, useTheme } from '@terp/ui';
import { router, Stack, useFocusEffect } from 'expo-router';
import { useCallback, useEffect, useRef, useState } from 'react';
import { Alert, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { PagedList } from '@/components/paged-list';
import { ReviewRow } from '@/components/review-row';
import { errorText } from '@/lib/errors';
import { usePaged } from '@/lib/use-paged';
import { ReviewApi, type Review } from '@/services/feedback.service';

/** C-13 my reviews (newest first, hidden ones with the reason): edit (backend decides: once, within 7 days) or delete. */
export default function MyReviews() {
  return (
    <MemberGate>
      <MyReviewsScreen />
    </MemberGate>
  );
}

function MyReviewsScreen() {
  const t = useT();
  const theme = useTheme();
  const list = usePaged((p) => ReviewApi.mine(p));
  const [error, setError] = useState('');
  const refresh = useRef(list.refresh);
  useEffect(() => {
    refresh.current = list.refresh;
  });
  const seen = useRef(false);
  // reload after coming back from the edit screen (not on the first focus: usePaged already loads)
  useFocusEffect(
    useCallback(() => {
      if (seen.current) void refresh.current();
      seen.current = true;
    }, []),
  );

  function remove(r: Review) {
    Alert.alert(t('common.delete'), t('rv.deleteConfirm'), [
      { text: t('common.cancel'), style: 'cancel' },
      {
        text: t('common.delete'),
        style: 'destructive',
        onPress: async () => {
          setError('');
          try {
            await ReviewApi.remove(String(r.id));
            list.remove(r.id);
          } catch (e) {
            setError(errorText(e, t));
          }
        },
      },
    ]);
  }

  return (
    <>
      <Stack.Screen options={{ title: t('rv.mine') }} />
      <PagedList
        testID="my-reviews"
        list={list}
        emptyText={t('rv.mineEmpty')}
        header={
          error ? (
            <AppText testID="my-reviews-error-text" color={theme.colors.danger}>
              {error}
            </AppText>
          ) : undefined
        }
        renderItem={(r) => (
          <ReviewRow r={r} mine>
            <View style={{ flexDirection: 'row', gap: 8 }}>
              {!r.edited && r.status !== 'HIDDEN' && (
                <Button
                  testID={`review-${r.id}-edit`}
                  variant="secondary"
                  title={t('common.edit')}
                  onPress={() =>
                    router.push({
                      pathname: '/reviews/write',
                      params: { id: String(r.id), rating: String(r.rating ?? 0), content: r.content ?? '', itemName: r.itemName ?? '' },
                    })
                  }
                  style={{ flex: 1 }}
                />
              )}
              <Button testID={`review-${r.id}-delete`} variant="ghost" title={t('common.delete')} onPress={() => remove(r)} style={{ flex: 1 }} />
            </View>
          </ReviewRow>
        )}
      />
    </>
  );
}
