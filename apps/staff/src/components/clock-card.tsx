import { useT } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { useState } from 'react';
import { View } from 'react-native';

import { errorText } from '@/lib/errors';
import { ApiError } from '@/lib/api';
import { formatTime } from '@/lib/format';
import { AttendanceApi, type Today } from '@/services/staff.service';

/**
 * Clock in / out for today (ATTENDANCE_SELF). The buttons follow the backend's canClockIn / canClockOut; times are the
 * company's (LocalTime from the backend). ATT_054 (IP restriction) gets an explanation: mobile data is refused.
 */
export function ClockCard({ today, onChanged }: { today: Today; onChanged: () => Promise<void> | void }) {
  const t = useT();
  const theme = useTheme();
  const [error, setError] = useState<ApiError>();
  const [done, setDone] = useState('');
  const r = today.record;
  const s = today.shift;

  async function act(kind: 'in' | 'out') {
    setError(undefined);
    setDone('');
    try {
      const rec = kind === 'in' ? await AttendanceApi.clockIn() : await AttendanceApi.clockOut();
      const time = formatTime(kind === 'in' ? rec?.clockIn : rec?.clockOut);
      setDone(t(kind === 'in' ? 'clock.clockedIn' : 'clock.clockedOut', { time }));
      await onChanged();
    } catch (e) {
      setError(e instanceof ApiError ? e : new ApiError(0, 'UNKNOWN', String(e)));
    }
  }

  return (
    <Card testID="clock-card">
      <AppText variant="subtitle">{t('clock.title')}</AppText>
      <AppText muted testID="clock-shift">
        {s?.name ? t('clock.shift', { name: s.name, start: formatTime(s.startTime), end: formatTime(s.endTime) }) : t('clock.noShift')}
      </AppText>
      {(r?.clockIn || r?.clockOut) && (
        <View style={{ flexDirection: 'row', gap: 16, flexWrap: 'wrap' }}>
          {!!r?.clockIn && <AppText testID="clock-in-at">{t('clock.inAt', { time: formatTime(r.clockIn) })}</AppText>}
          {!!r?.clockOut && <AppText testID="clock-out-at">{t('clock.outAt', { time: formatTime(r.clockOut) })}</AppText>}
          {r?.late && <AppText color={theme.colors.warning}>{t('clock.late')}</AppText>}
          {r?.earlyDeparture && <AppText color={theme.colors.warning}>{t('clock.early')}</AppText>}
        </View>
      )}
      {!!done && (
        <AppText testID="clock-done-msg" color={theme.colors.success}>
          {done}
        </AppText>
      )}
      {error && (
        <View style={{ gap: 4 }}>
          <AppText testID="clock-error" color={theme.colors.danger}>
            {errorText(error, t)}
          </AppText>
          {error.code === 'ATT_054' && <AppText muted>{t('clock.ipNote')}</AppText>}
        </View>
      )}
      {today.canClockIn ? (
        <Button testID="clock-in" title={t('clock.in')} onPress={() => act('in')} />
      ) : today.canClockOut ? (
        <Button testID="clock-out" title={t('clock.out')} onPress={() => act('out')} />
      ) : (
        <AppText testID="clock-finished" muted>
          {t('clock.done')}
        </AppText>
      )}
    </Card>
  );
}
