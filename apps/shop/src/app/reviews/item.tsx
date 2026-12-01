import { useT } from '@terp/i18n';
import { Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { PagedList } from '@/components/paged-list';
import { ReviewRow } from '@/components/review-row';
import { Segmented } from '@/components/segmented';
import { usePaged } from '@/lib/use-paged';
import { ReviewApi, type ReviewSort } from '@/services/feedback.service';

/** C-13 every visible review of an item, newest / highest / lowest first. */
export default function ItemReviews() {
  return (
    <MemberGate>
      <ItemReviewsScreen />
    </MemberGate>
  );
}

function ItemReviewsScreen() {
  const t = useT();
  const { itemId: raw, name } = useLocalSearchParams<{ itemId?: string; name?: string }>();
  const itemId = typeof raw === 'string' ? raw : '';
  const [sort, setSort] = useState<ReviewSort>('NEWEST');
  const list = usePaged(async (p) => (await ReviewApi.forItem(itemId, p, sort)).reviews ?? { content: [], last: true }, [itemId, sort]);
  return (
    <>
      <Stack.Screen options={{ title: name ? String(name) : t('rv.title') }} />
      <PagedList
        testID="item-reviews"
        list={list}
        emptyText={t('rv.empty')}
        header={
          <View style={{ marginBottom: 8 }}>
            <Segmented
              testID="item-reviews-sort"
              value={sort}
              onChange={setSort}
              options={[
                { key: 'NEWEST', label: t('rv.sort.NEWEST') },
                { key: 'HIGHEST', label: t('rv.sort.HIGHEST') },
                { key: 'LOWEST', label: t('rv.sort.LOWEST') },
              ]}
            />
          </View>
        }
        renderItem={(r) => <ReviewRow r={r} />}
      />
    </>
  );
}
