import { useLanguage, useT, type TranslationKey } from '@terp/i18n';
import { AppText, Card, useTheme } from '@terp/ui';
import { router, Stack } from 'expo-router';
import { Pressable, View } from 'react-native';

import { PagedList } from '@/components/paged-list';
import { useCompanyTimeZone } from '@/lib/company';
import { formatInstant } from '@/lib/format';
import { usePaged } from '@/lib/use-paged';
import { TicketApi, type TicketRow } from '@/services/ticket.service';

/** S-15 my support tickets (backend scope OWN for an employee), last updated first. */
export default function Tickets() {
  const t = useT();
  const list = usePaged((p) => TicketApi.list(p));
  return (
    <>
      <Stack.Screen options={{ title: t('tk.title') }} />
      <PagedList
        testID="tickets"
        list={list}
        emptyText={t('tk.empty')}
        header={
          <Card style={{ marginBottom: 8 }}>
            <AppText variant="caption" muted>
              {t('tk.noCreate')}
            </AppText>
          </Card>
        }
        renderItem={(row) => <TicketItem row={row} />}
      />
    </>
  );
}

function TicketItem({ row }: { row: TicketRow }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const tz = useCompanyTimeZone();
  return (
    <Pressable
      testID={`ticket-${row.id}`}
      accessibilityRole="button"
      onPress={() => row.id && router.push({ pathname: '/tickets/[id]', params: { id: row.id } })}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 4 }}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', gap: 8 }}>
        <AppText variant="label" style={{ flex: 1 }}>
          {row.subject ?? '-'}
        </AppText>
        <AppText variant="caption" color={row.status === 'CLOSED' ? theme.colors.textMuted : theme.colors.primary}>
          {row.status ? t(`tk.st.${row.status}` as TranslationKey) : '-'}
        </AppText>
      </View>
      <AppText variant="caption" muted>
        {[row.ticketNumber, row.categoryName, formatInstant(row.updatedDate ?? row.createdDate, lang, tz)].filter(Boolean).join(' · ')}
      </AppText>
    </Pressable>
  );
}
