import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useMemo, useState } from 'react';
import { RefreshControl, ScrollView, View } from 'react-native';

import { useCompanyTimeZone } from '@/lib/company';
import { daysBetween, monthRange, todayIn } from '@/lib/dates';
import { errorText } from '@/lib/errors';
import { formatDate, formatTime } from '@/lib/format';
import { useLoad } from '@/lib/use-load';
import { CalendarApi, type CalendarEvent, type CalendarKind } from '@/services/self-service.service';

const KIND: Record<CalendarKind, TranslationKey> = {
  MEETING: 'cal.kind.MEETING',
  HOLIDAY: 'cal.kind.HOLIDAY',
  LEAVE: 'cal.kind.LEAVE',
  BIRTHDAY: 'cal.kind.BIRTHDAY',
  SALES_INVOICE: 'cal.kind.SALES_INVOICE',
  PURCHASE_INVOICE: 'cal.kind.PURCHASE_INVOICE',
  EVENT: 'cal.kind.EVENT',
  DEAL_TASK: 'cal.kind.DEAL_TASK',
  LEAD_TASK: 'cal.kind.LEAD_TASK',
  CONTRACT_END: 'cal.kind.CONTRACT_END',
  PROJECT_TASK: 'cal.kind.PROJECT_TASK',
  ZOOM_MEETING: 'cal.kind.ZOOM_MEETING',
  INTERVIEW: 'cal.kind.INTERVIEW',
};

/**
 * S-12: one month as an agenda (days with something on them). report-service merges every module the user may read;
 * kinds without access come back in `unavailable` and are only mentioned. Multi-day items are listed on each day.
 */
export default function Calendar() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  const today = todayIn(tz);
  const [delta, setDelta] = useState(0);
  const range = monthRange(today, delta);
  const cal = useLoad(() => CalendarApi.range(range.from, range.to), [range.from, range.to]);

  const days = useMemo(() => {
    const byDay = new Map<string, CalendarEvent[]>();
    for (const e of cal.data?.events ?? []) {
      if (!e.start) continue;
      const end = e.end && e.end >= e.start ? e.end : e.start;
      for (const d of daysBetween(e.start < range.from ? range.from : e.start, end > range.to ? range.to : end))
        byDay.set(d, [...(byDay.get(d) ?? []), e]);
    }
    return [...byDay.entries()]
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([day, events]) => ({
        day,
        events: events.sort((a, b) => (a.allDay === b.allDay ? (a.startTime ?? '').localeCompare(b.startTime ?? '') : a.allDay ? -1 : 1)),
      }));
  }, [cal.data, range.from, range.to]);

  const hidden = Object.keys(cal.data?.unavailable ?? {}).length > 0;

  return (
    <>
      <Stack.Screen options={{ title: t('me.calendar') }} />
      <View style={{ flexDirection: 'row', gap: 8, padding: 16, paddingBottom: 0, backgroundColor: theme.colors.background }}>
        <Button testID="cal-prev" variant="secondary" title="‹" onPress={() => setDelta((d) => d - 1)} style={{ width: 56 }} />
        <Button testID="cal-today" variant="secondary" title={t('cal.today')} onPress={() => setDelta(0)} style={{ flex: 1 }} />
        <Button testID="cal-next" variant="secondary" title="›" onPress={() => setDelta((d) => d + 1)} style={{ width: 56 }} />
      </View>
      <AppText variant="subtitle" testID="cal-month" style={{ paddingHorizontal: 16, paddingTop: 12, backgroundColor: theme.colors.background }}>
        {`${String(range.month).padStart(2, '0')}/${range.year}`}
      </AppText>
      {cal.loading ? (
        <Loading />
      ) : cal.error ? (
        <ErrorView message={errorText(cal.error, t)} onRetry={cal.reload} retryLabel={t('state.retry')} testID="cal-error" />
      ) : (
        <ScrollView
          testID="cal-list"
          style={{ backgroundColor: theme.colors.background }}
          contentContainerStyle={{ padding: 16, gap: 10, flexGrow: 1 }}
          refreshControl={<RefreshControl refreshing={cal.refreshing} onRefresh={cal.reload} tintColor={theme.colors.primary} />}>
          {hidden && (
            <AppText variant="caption" muted testID="cal-hidden">
              {t('cal.hidden')}
            </AppText>
          )}
          {days.length === 0 ? (
            <EmptyView title={t('cal.empty')} testID="cal-empty" />
          ) : (
            days.map(({ day, events }) => (
              <Card key={day} testID={`cal-day-${day}`} style={day === today ? { borderColor: theme.colors.primary, borderWidth: 1 } : undefined}>
                <AppText variant="label" color={day === today ? theme.colors.primary : undefined}>
                  {formatDate(day, lang)}
                </AppText>
                {events.map((e, i) => (
                  <View key={`${e.kind}-${e.id ?? i}`} style={{ flexDirection: 'row', gap: 8 }}>
                    <AppText variant="caption" muted style={{ width: 92 }}>
                      {e.allDay || !e.startTime ? t('cal.allDay') : `${formatTime(e.startTime)}${e.endTime ? `–${formatTime(e.endTime)}` : ''}`}
                    </AppText>
                    <View style={{ flex: 1 }}>
                      <AppText variant="caption">{e.title ?? '-'}</AppText>
                      <AppText variant="caption" muted>
                        {e.kind ? t(KIND[e.kind]) : ''}
                      </AppText>
                    </View>
                  </View>
                ))}
              </Card>
            ))
          )}
        </ScrollView>
      )}
    </>
  );
}
