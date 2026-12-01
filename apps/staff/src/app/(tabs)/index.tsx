import { useLanguage, useT } from '@terp/i18n';
import { AppText, Card, ErrorView, Loading, useTheme } from '@terp/ui';
import { RefreshControl, ScrollView, View } from 'react-native';

import { ClockCard } from '@/components/clock-card';
import { LeaveCard } from '@/components/leave-card';
import { formatDate } from '@/lib/format';
import { useSession } from '@/lib/session';
import { useLoad } from '@/lib/use-load';
import { errorText } from '@/lib/errors';
import {
  announcementRows,
  AttendanceApi,
  DashboardApi,
  NO_EMPLOYEE_CODES,
  type MyDashboard,
} from '@/services/staff.service';

/**
 * My dashboard (S-03) + clock in/out (S-04) + leave summary (S-07a). The three calls are independent: one failing
 * (no permission, no employee profile, service down) never hides the others.
 */
export default function Home() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const s = useSession();
  const dash = useLoad(() => DashboardApi.my());
  const today = useLoad(() => AttendanceApi.today());
  const leave = useLoad(() => AttendanceApi.myLeave());

  const noEmployee = [today.error, leave.error].some((e) => e?.code && NO_EMPLOYEE_CODES.includes(e.code));
  const refreshing = dash.refreshing || today.refreshing || leave.refreshing;
  const reloadAll = () => Promise.all([dash.reload(), today.reload(), leave.reload()]).then(() => undefined);

  if (dash.loading && today.loading && leave.loading) return <Loading />;

  const profile = dash.data?.parts?.myProfile?.data;
  const name = profile?.fullName ?? (s.status === 'signedIn' ? s.me.username : '') ?? '';
  const announcements = announcementRows((dash.data as MyDashboard | undefined)?.parts?.myAnnouncements);

  return (
    <ScrollView
      testID="home-screen"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 12 }}
      refreshControl={<RefreshControl refreshing={refreshing} onRefresh={reloadAll} tintColor={theme.colors.primary} />}>
      <View>
        <AppText variant="title" testID="home-name">
          {t('home.hello', { name })}
        </AppText>
        {!!profile?.designation && (
          <AppText muted>{[profile.designation, profile.department, profile.branch].filter(Boolean).join(' · ')}</AppText>
        )}
      </View>

      {noEmployee ? (
        <Card testID="home-no-profile">
          <AppText muted>{t('home.noProfile')}</AppText>
        </Card>
      ) : (
        <>
          {today.data ? (
            <ClockCard today={today.data} onChanged={() => Promise.all([today.reload(), leave.reload()]).then(() => undefined)} />
          ) : today.error ? (
            <Card>
              <ErrorView message={errorText(today.error, t)} onRetry={today.reload} retryLabel={t('state.retry')} testID="clock-load-error" />
            </Card>
          ) : null}
          {leave.data ? (
            <LeaveCard leave={leave.data} />
          ) : leave.error ? (
            <Card>
              <ErrorView message={errorText(leave.error, t)} onRetry={leave.reload} retryLabel={t('state.retry')} testID="leave-load-error" />
            </Card>
          ) : null}
        </>
      )}

      <Card testID="ann-card">
        <AppText variant="subtitle">{t('ann.title')}</AppText>
        {announcements.length === 0 ? (
          <AppText muted>{t('ann.none')}</AppText>
        ) : (
          announcements.map((a, i) => (
            <View key={a.id ?? String(i)} style={{ gap: 2 }}>
              <AppText variant="label" color={a.highPriority ? theme.colors.danger : undefined}>
                {a.title ?? '-'}
              </AppText>
              {!!a.shortDescription && (
                <AppText variant="caption" muted numberOfLines={2}>
                  {a.shortDescription}
                </AppText>
              )}
              <AppText variant="caption" muted>
                {formatDate(a.startDate, lang)}
              </AppText>
            </View>
          ))
        )}
      </Card>
    </ScrollView>
  );
}
