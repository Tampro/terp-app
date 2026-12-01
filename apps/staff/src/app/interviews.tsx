import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { formatDate, formatTime } from '@/lib/format';
import { openHttps } from '@/lib/open-url';
import { usePaged } from '@/lib/use-paged';
import { CalendarApi, type Interview, type InterviewStatus } from '@/services/self-service.service';

const STATUS: Record<InterviewStatus, TranslationKey> = {
  SCHEDULED: 'iv.status.SCHEDULED',
  COMPLETED: 'iv.status.COMPLETED',
  CANCELLED: 'iv.status.CANCELLED',
  NO_SHOW: 'iv.status.NO_SHOW',
};

/** S-12b: interviews where I am on the panel, from today. REC_069 = no employee profile → a note. */
export default function Interviews() {
  const t = useT();
  const list = usePaged((p) => CalendarApi.myInterviews(p));
  return (
    <>
      <Stack.Screen options={{ title: t('me.interviews') }} />
      <PagedList
        testID="interviews"
        list={list}
        emptyText={t('iv.empty')}
        noteCodes={['REC_069', 'EMP_001']}
        noteText={t('common.noProfile')}
        renderItem={(iv) => <InterviewRow iv={iv} />}
      />
    </>
  );
}

function InterviewRow({ iv }: { iv: Interview }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  return (
    <Card testID={`interview-${iv.id}`}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flexShrink: 1 }}>
          {iv.candidate?.fullName ?? '-'}
        </AppText>
        <AppText variant="caption" color={iv.status === 'SCHEDULED' ? theme.colors.primary : theme.colors.textMuted}>
          {iv.status ? t(STATUS[iv.status]) : '-'}
        </AppText>
      </View>
      {!!iv.candidate?.jobTitle && <AppText variant="caption">{iv.candidate.jobTitle}</AppText>}
      <AppText variant="caption" muted>
        {[
          `${formatDate(iv.date, lang)} ${formatTime(iv.startTime)}`,
          iv.durationMinutes ? t('iv.minutes', { n: iv.durationMinutes }) : null,
          iv.round?.name,
          iv.interviewType?.name,
        ]
          .filter(Boolean)
          .join(' · ')}
      </AppText>
      {!!iv.location && <AppText variant="caption">{iv.location}</AppText>}
      {iv.feedbackSubmitted && (
        <AppText variant="caption" color={theme.colors.success}>
          {t('iv.feedbackDone')}
        </AppText>
      )}
      {iv.status === 'SCHEDULED' && /^https:\/\//i.test(iv.meetingLink ?? '') && (
        <Button testID={`interview-${iv.id}-join`} variant="secondary" title={t('iv.join')} onPress={() => openHttps(iv.meetingLink)} />
      )}
    </Card>
  );
}
