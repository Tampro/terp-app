import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { useCompanyTimeZone } from '@/lib/company';
import { errorText } from '@/lib/errors';
import { formatDate, formatInstant } from '@/lib/format';
import { openHttps } from '@/lib/open-url';
import { usePaged } from '@/lib/use-paged';
import { DocumentsApi, type Acknowledgment, type AckStatus } from '@/services/self-service.service';

const STATUS: Record<AckStatus, TranslationKey> = {
  PENDING: 'doc.status.PENDING',
  ACKNOWLEDGED: 'doc.status.ACKNOWLEDGED',
  EXEMPTED: 'doc.status.EXEMPTED',
};

/** S-10: HR documents assigned to me. "I have read it" first; the file opens only after that (backend DOC_026). */
export default function Documents() {
  const t = useT();
  const list = usePaged((p) => DocumentsApi.my(p));
  return (
    <>
      <Stack.Screen options={{ title: t('me.documents') }} />
      <PagedList
        testID="docs"
        list={list}
        emptyText={t('doc.empty')}
        noteCodes={['DOC_001']}
        noteText={t('inbox.noCompany')}
        renderItem={(a) => <DocumentRow ack={a} onChanged={list.replace} />}
      />
    </>
  );
}

function DocumentRow({ ack, onChanged }: { ack: Acknowledgment; onChanged: (a: Acknowledgment) => void }) {
  const t = useT();
  const lang = useLanguage();
  const tz = useCompanyTimeZone();
  const theme = useTheme();
  const [error, setError] = useState('');
  const pending = ack.status === 'PENDING';

  async function acknowledge() {
    setError('');
    try {
      onChanged(await DocumentsApi.acknowledge(ack.id ?? ''));
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  async function open() {
    setError('');
    try {
      const res = await DocumentsApi.download(ack.id ?? '');
      if (!(await openHttps(res?.url))) setError(t('state.unknownError'));
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Card testID={`doc-${ack.id}`}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flexShrink: 1 }}>
          {ack.document?.title ?? '-'}
        </AppText>
        <AppText variant="caption" color={pending ? (ack.overdue ? theme.colors.danger : theme.colors.warning) : theme.colors.success}>
          {ack.overdue && pending ? t('doc.overdue') : ack.status ? t(STATUS[ack.status]) : '-'}
        </AppText>
      </View>
      {!!ack.document?.description && (
        <AppText variant="caption" muted numberOfLines={3}>
          {ack.document.description}
        </AppText>
      )}
      {!!ack.note && <AppText variant="caption">{ack.note}</AppText>}
      <AppText variant="caption" muted>
        {[ack.assignedByName && t('doc.from', { name: ack.assignedByName }), ack.dueDate && t('doc.due', { date: formatDate(ack.dueDate, lang) })]
          .filter(Boolean)
          .join(' · ')}
      </AppText>
      {ack.acknowledgedAt && (
        <AppText variant="caption" muted>
          {t('doc.acknowledgedAt', { date: formatInstant(ack.acknowledgedAt, lang, tz) })}
        </AppText>
      )}
      {!!error && (
        <AppText variant="caption" color={theme.colors.danger} testID={`doc-${ack.id}-error`}>
          {error}
        </AppText>
      )}
      {pending ? (
        <>
          <AppText variant="caption" muted>
            {t('doc.openHint')}
          </AppText>
          <Button testID={`doc-${ack.id}-ack`} title={t('doc.acknowledge')} onPress={acknowledge} />
        </>
      ) : ack.status === 'ACKNOWLEDGED' ? (
        <Button testID={`doc-${ack.id}-open`} variant="secondary" title={t('doc.open')} onPress={open} />
      ) : null}
    </Card>
  );
}
