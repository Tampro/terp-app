import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Card, useTheme } from '@terp/ui';
import { View } from 'react-native';

import { formatAmount, formatDate } from '@/lib/format';
import type { LeaveStatus, MyLeave } from '@/services/staff.service';

const STATUS_KEY: Record<LeaveStatus, TranslationKey> = {
  PENDING: 'leave.status.PENDING',
  APPROVED: 'leave.status.APPROVED',
  REJECTED: 'leave.status.REJECTED',
};

/** GET /attendance/me/leave: balances of this year, pending count, the 5 latest requests (read only: G-16 for create). */
export function LeaveCard({ leave }: { leave: MyLeave }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const balances = leave.balances ?? [];
  const recent = leave.recentApplications ?? [];
  const statusColor = (s?: LeaveStatus) =>
    s === 'APPROVED' ? theme.colors.success : s === 'REJECTED' ? theme.colors.danger : theme.colors.warning;

  return (
    <Card testID="leave-card">
      <AppText variant="subtitle">{t('leave.title', { year: leave.year ?? '' })}</AppText>
      {balances.length === 0 ? (
        <AppText muted>{t('leave.none')}</AppText>
      ) : (
        balances.map((b, i) => (
          <View key={b.leaveType?.id ?? String(i)} style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
            <AppText style={{ flexShrink: 1 }}>{b.leaveType?.name ?? '-'}</AppText>
            <AppText testID={`leave-balance-${b.leaveType?.id ?? i}`}>
              {t('leave.available', { available: formatAmount(b.available), total: formatAmount(b.total) })}
            </AppText>
          </View>
        ))
      )}
      {(leave.pendingApplications ?? 0) > 0 && (
        <AppText color={theme.colors.warning} testID="leave-pending">
          {t('leave.pending', { n: leave.pendingApplications ?? 0 })}
        </AppText>
      )}
      {recent.length > 0 && (
        <View style={{ gap: 6, marginTop: 4 }}>
          <AppText variant="label">{t('leave.recent')}</AppText>
          {recent.map((a, i) => (
            <View key={a.id ?? String(i)} style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
              <AppText variant="caption" style={{ flexShrink: 1 }}>
                {a.leaveType?.name ?? '-'} · {formatDate(a.startDate, lang)} – {formatDate(a.endDate, lang)} ·{' '}
                {t('leave.days', { n: a.totalDays ?? 0 })}
              </AppText>
              <AppText variant="caption" color={statusColor(a.status)}>
                {a.status ? t(STATUS_KEY[a.status]) : '-'}
              </AppText>
            </View>
          ))}
        </View>
      )}
    </Card>
  );
}
