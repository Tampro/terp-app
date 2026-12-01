import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, TextField, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { Segmented } from '@/components/segmented';
import { errorText } from '@/lib/errors';
import { formatDate } from '@/lib/format';
import { usePaged } from '@/lib/use-paged';
import { LifecycleApi, type Award, type Warning, type WarningStatus } from '@/services/self-service.service';

const STATUS: Record<WarningStatus, TranslationKey> = {
  PENDING: 'rec.status.PENDING',
  APPROVED: 'rec.status.APPROVED',
  REJECTED: 'rec.status.REJECTED',
};
const NO_PROFILE = ['EMP_041'];

/** S-11: my warnings (respond while PENDING) and my awards. */
export default function Records() {
  const t = useT();
  const [tab, setTab] = useState<'warnings' | 'awards'>('warnings');
  const warnings = usePaged((p) => LifecycleApi.myWarnings(p));
  const awards = usePaged((p) => LifecycleApi.myAwards(p));
  const header = (
    <Segmented
      testID="rec-tab"
      value={tab}
      onChange={setTab}
      options={[
        { key: 'warnings', label: t('rec.warnings') },
        { key: 'awards', label: t('rec.awards') },
      ]}
    />
  );
  return (
    <>
      <Stack.Screen options={{ title: t('me.records') }} />
      {tab === 'warnings' ? (
        <PagedList
          testID="warnings"
          list={warnings}
          header={header}
          emptyText={t('rec.noWarnings')}
          noteCodes={NO_PROFILE}
          noteText={t('common.noProfile')}
          renderItem={(w) => <WarningRow w={w} onChanged={warnings.replace} />}
        />
      ) : (
        <PagedList
          testID="awards"
          list={awards}
          header={header}
          emptyText={t('rec.noAwards')}
          noteCodes={NO_PROFILE}
          noteText={t('common.noProfile')}
          renderItem={(a) => <AwardRow a={a} />}
        />
      )}
    </>
  );
}

function WarningRow({ w, onChanged }: { w: Warning; onChanged: (w: Warning) => void }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const [editing, setEditing] = useState(false);
  const [text, setText] = useState(w.employeeResponse ?? '');
  const [error, setError] = useState('');
  const pending = w.status === 'PENDING';

  async function send() {
    setError('');
    const v = text.trim();
    if (!v) return setError(t('common.required'));
    if (v.length > 5000) return setError(t('common.maxLength', { n: 5000 }));
    try {
      onChanged(await LifecycleApi.respond(w.id ?? '', v));
      setEditing(false);
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Card testID={`warning-${w.id}`}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flexShrink: 1 }}>
          {w.subject ?? w.warningType?.name ?? '-'}
        </AppText>
        <AppText variant="caption" color={pending ? theme.colors.warning : theme.colors.textMuted}>
          {w.status ? t(STATUS[w.status]) : '-'}
        </AppText>
      </View>
      <AppText variant="caption" muted>
        {[formatDate(w.warningDate, lang), w.warningType?.name, w.severity?.name, w.warnedBy?.fullName && t('rec.by', { name: w.warnedBy.fullName })]
          .filter(Boolean)
          .join(' · ')}
      </AppText>
      {!!w.description && <AppText variant="caption">{w.description}</AppText>}
      {!!w.expiryDate && (
        <AppText variant="caption" muted>
          {t('rec.expires', { date: formatDate(w.expiryDate, lang) })}
        </AppText>
      )}
      {!!w.employeeResponse && !editing && (
        <View style={{ gap: 2 }}>
          <AppText variant="label">{t('rec.yourResponse')}</AppText>
          <AppText variant="caption" testID={`warning-${w.id}-response`}>
            {w.employeeResponse}
          </AppText>
        </View>
      )}
      {pending &&
        (editing ? (
          <>
            <TextField
              testID={`warning-${w.id}-input`}
              label={t('rec.yourResponse')}
              hint={t('rec.responseHint')}
              multiline
              maxLength={5000}
              value={text}
              onChangeText={setText}
              error={error || undefined}
              style={{ minHeight: 96, textAlignVertical: 'top' }}
            />
            <Button testID={`warning-${w.id}-send`} title={t('rec.send')} onPress={send} />
          </>
        ) : (
          <Button testID={`warning-${w.id}-respond`} variant="secondary" title={t('rec.respond')} onPress={() => setEditing(true)} />
        ))}
      {!!error && !editing && (
        <AppText variant="caption" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
    </Card>
  );
}

function AwardRow({ a }: { a: Award }) {
  const t = useT();
  const lang = useLanguage();
  return (
    <Card testID={`award-${a.id}`}>
      <AppText variant="label">{a.awardType?.name ?? '-'}</AppText>
      <AppText variant="caption" muted>
        {formatDate(a.awardDate, lang)}
      </AppText>
      {!!a.gift && <AppText variant="caption">{t('rec.gift', { gift: a.gift })}</AppText>}
      {!!a.description && <AppText variant="caption">{a.description}</AppText>}
    </Card>
  );
}
