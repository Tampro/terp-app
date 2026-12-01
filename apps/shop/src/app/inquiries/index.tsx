import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, useTheme } from '@terp/ui';
import { router, Stack, useFocusEffect } from 'expo-router';
import { useCallback, useEffect, useRef } from 'react';
import { Pressable, View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { PagedList } from '@/components/paged-list';
import { usePaged } from '@/lib/use-paged';
import { InquiryApi, type Inquiry } from '@/services/feedback.service';

/** C-13 my questions (1:1 and product, newest first, answers included) + "ask a 1:1 question". */
export default function MyInquiries() {
  return (
    <MemberGate>
      <MyInquiriesScreen />
    </MemberGate>
  );
}

function MyInquiriesScreen() {
  const t = useT();
  const list = usePaged((p) => InquiryApi.mine(p));
  const refresh = useRef(list.refresh);
  useEffect(() => {
    refresh.current = list.refresh;
  });
  const seen = useRef(false);
  useFocusEffect(
    useCallback(() => {
      if (seen.current) void refresh.current();
      seen.current = true;
    }, []),
  );
  return (
    <>
      <Stack.Screen options={{ title: t('iq.mine') }} />
      <PagedList
        testID="my-inquiries"
        list={list}
        emptyText={t('iq.mineEmpty')}
        header={
          <View style={{ marginBottom: 8 }}>
            <Button testID="my-inquiries-ask" title={t('iq.askOneToOne')} onPress={() => router.push('/inquiries/ask')} />
          </View>
        }
        renderItem={(q) => <InquiryItem q={q} />}
      />
    </>
  );
}

function InquiryItem({ q }: { q: Inquiry }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const answered = q.status === 'ANSWERED';
  const head = q.kind === 'PRODUCT' ? (q.itemName ?? t('iq.kind.PRODUCT')) : (q.title ?? '-');
  return (
    <Pressable
      testID={`inquiry-${q.id}`}
      accessibilityRole="button"
      onPress={() => q.id && router.push({ pathname: '/inquiries/[id]', params: { id: q.id } })}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 4 }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flex: 1 }} numberOfLines={1}>
          {head}
        </AppText>
        <AppText variant="caption" color={answered ? theme.colors.primary : theme.colors.textMuted}>
          {t(answered ? 'iq.st.ANSWERED' : 'iq.st.OPEN')}
        </AppText>
      </View>
      <AppText variant="caption" muted numberOfLines={1}>
        {[
          q.kind ? t(`iq.kind.${q.kind}` as TranslationKey) : null,
          q.category ? t(`iq.cat.${q.category}` as TranslationKey) : null,
          q.createdDate ? new Date(q.createdDate).toLocaleDateString(lang) : null,
        ]
          .filter(Boolean)
          .join(' · ')}
      </AppText>
    </Pressable>
  );
}
