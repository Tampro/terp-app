import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Card } from '@terp/ui';

import { formatWon } from '@/lib/money';
import { useLoad } from '@/lib/use-load';
import { AftersaleApi } from '@/services/aftersale.service';

/**
 * A grade needs BOTH the spend and the number of orders (backend GradeRules.grade): name only what is still missing.
 */
export function nextKey(spendMissing: number, ordersMissing: number): 'gr.nextBoth' | 'gr.nextSpend' | 'gr.nextOrders' {
  if (spendMissing > 0 && ordersMissing > 0) return 'gr.nextBoth';
  return spendMissing > 0 ? 'gr.nextSpend' : 'gr.nextOrders';
}

/** C-14 my grade (FAMILY until computed) and what is missing for the next one. Hidden if it cannot be read. */
export function GradeCard() {
  const t = useT();
  const g = useLoad(() => AftersaleApi.grade());
  if (!g.data?.grade) return null;
  const d = g.data;
  return (
    <Card testID="grade-card">
      <AppText variant="label">{t('gr.title')}</AppText>
      <AppText variant="title" testID="grade-name">
        {t(`gr.${d.grade}` as TranslationKey)}
      </AppText>
      {d.next ? (
        <AppText testID="grade-next">
          {t(nextKey(Number(d.next.spendMissing ?? 0), d.next.ordersMissing ?? 0), {
            amount: formatWon(d.next.spendMissing),
            n: d.next.ordersMissing ?? 0,
            grade: d.next.grade ? t(`gr.${d.next.grade}` as TranslationKey) : '-',
          })}
        </AppText>
      ) : (
        <AppText muted>{t('gr.top')}</AppText>
      )}
      {d.running && (
        <AppText variant="caption" muted>
          {t('gr.running', { amount: formatWon(d.running.spend), n: d.running.orders ?? 0 })}
        </AppText>
      )}
    </Card>
  );
}
