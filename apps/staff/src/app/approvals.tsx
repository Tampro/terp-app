import { useLanguage, useT } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, TextField, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { Segmented } from '@/components/segmented';
import { errorText } from '@/lib/errors';
import { formatDate, formatTime } from '@/lib/format';
import { useCan } from '@/lib/session';
import { usePaged } from '@/lib/use-paged';
import { ApprovalsApi, type CompanyEvent, type LeaveApplication } from '@/services/self-service.service';

/**
 * S-13: pending leave requests (LEAVE_MANAGE) and company events (EVENT_APPROVE). Tabs follow the permissions (UI hint;
 * the backend re-checks). A decided row leaves the list.
 */
export default function Approvals() {
  const t = useT();
  const canLeave = useCan('LEAVE_MANAGE');
  const canEvents = useCan('EVENT_APPROVE');
  const [tab, setTab] = useState<'leave' | 'events'>(canLeave ? 'leave' : 'events');
  const leave = usePaged((p) => (canLeave ? ApprovalsApi.pendingLeave(p) : Promise.resolve({ content: [], last: true })), [canLeave]);
  const events = usePaged((p) => (canEvents ? ApprovalsApi.pendingEvents(p) : Promise.resolve({ content: [], last: true })), [canEvents]);

  if (!canLeave && !canEvents)
    return (
      <>
        <Stack.Screen options={{ title: t('me.approvals') }} />
        <EmptyView title={t('common.noPermission')} testID="approvals-none" />
      </>
    );

  const options = [
    ...(canLeave ? [{ key: 'leave' as const, label: t('ap.leave') }] : []),
    ...(canEvents ? [{ key: 'events' as const, label: t('ap.events') }] : []),
  ];
  const header = options.length > 1 ? <Segmented testID="ap-tab" value={tab} onChange={setTab} options={options} /> : undefined;

  return (
    <>
      <Stack.Screen options={{ title: t('me.approvals') }} />
      {tab === 'leave' ? (
        <PagedList
          testID="ap-leave"
          list={leave}
          header={header}
          emptyText={t('ap.noLeave')}
          renderItem={(a) => <LeaveRow a={a} onDone={() => leave.remove(a.id)} />}
        />
      ) : (
        <PagedList
          testID="ap-events"
          list={events}
          header={header}
          emptyText={t('ap.noEvents')}
          renderItem={(e) => <EventRow e={e} onDone={() => events.remove(e.id)} />}
        />
      )}
    </>
  );
}

function LeaveRow({ a, onDone }: { a: LeaveApplication; onDone: () => void }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const [comment, setComment] = useState('');
  const [error, setError] = useState('');

  async function decide(kind: 'approve' | 'reject') {
    setError('');
    if (comment.length > 1000) return setError(t('common.maxLength', { n: 1000 }));
    try {
      if (kind === 'approve') await ApprovalsApi.approveLeave(a.id ?? '', comment.trim() || undefined);
      else await ApprovalsApi.rejectLeave(a.id ?? '', comment.trim() || undefined);
      onDone();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Card testID={`ap-leave-${a.id}`}>
      <AppText variant="label">{a.employee?.fullName ?? '-'}</AppText>
      <AppText variant="caption">
        {a.leaveType?.name ?? '-'} ·{' '}
        {t('ap.days', { n: a.days ?? 0, from: formatDate(a.startDate, lang), to: formatDate(a.endDate, lang) })}
      </AppText>
      {!!a.reason && <AppText variant="caption" muted>{a.reason}</AppText>}
      <TextField testID={`ap-leave-${a.id}-comment`} label={t('ap.comment')} value={comment} onChangeText={setComment} maxLength={1000} />
      {!!error && (
        <AppText variant="caption" color={theme.colors.danger} testID={`ap-leave-${a.id}-error`}>
          {error}
        </AppText>
      )}
      <View style={{ flexDirection: 'row', gap: 8 }}>
        <Button testID={`ap-leave-${a.id}-reject`} variant="secondary" title={t('ap.reject')} onPress={() => decide('reject')} style={{ flex: 1 }} />
        <Button testID={`ap-leave-${a.id}-approve`} title={t('ap.approve')} onPress={() => decide('approve')} style={{ flex: 1 }} />
      </View>
    </Card>
  );
}

function EventRow({ e, onDone }: { e: CompanyEvent; onDone: () => void }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const [error, setError] = useState('');

  async function decide(kind: 'approve' | 'reject') {
    setError('');
    try {
      if (kind === 'approve') await ApprovalsApi.approveEvent(e.id ?? '');
      else await ApprovalsApi.rejectEvent(e.id ?? '');
      onDone();
    } catch (err) {
      setError(errorText(err, t));
    }
  }

  return (
    <Card testID={`ap-event-${e.id}`}>
      <AppText variant="label">{e.title ?? '-'}</AppText>
      <AppText variant="caption">
        {[
          e.eventType?.name,
          `${formatDate(e.startDate, lang)}${e.endDate && e.endDate !== e.startDate ? ` – ${formatDate(e.endDate, lang)}` : ''}`,
          e.startTime ? `${formatTime(e.startTime)}${e.endTime ? `–${formatTime(e.endTime)}` : ''}` : null,
          e.location,
        ]
          .filter(Boolean)
          .join(' · ')}
      </AppText>
      {!!e.description && (
        <AppText variant="caption" muted numberOfLines={3}>
          {e.description}
        </AppText>
      )}
      {!!error && (
        <AppText variant="caption" color={theme.colors.danger} testID={`ap-event-${e.id}-error`}>
          {error}
        </AppText>
      )}
      <View style={{ flexDirection: 'row', gap: 8 }}>
        <Button testID={`ap-event-${e.id}-reject`} variant="secondary" title={t('ap.reject')} onPress={() => decide('reject')} style={{ flex: 1 }} />
        <Button testID={`ap-event-${e.id}-approve`} title={t('ap.approve')} onPress={() => decide('approve')} style={{ flex: 1 }} />
      </View>
    </Card>
  );
}
