import { useLanguage, useT } from '@terp/i18n';
import { AppText, Card, useTheme } from '@terp/ui';
import type { ReactNode } from 'react';
import { View } from 'react-native';

import { Stars } from '@/components/stars';
import type { Review } from '@/services/feedback.service';

/** One review: stars, author (masked) or item name, date, text; hidden ones show the reason (author view only). */
export function ReviewRow({ r, mine, children }: { r: Review; mine?: boolean; children?: ReactNode }) {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const date = r.createdDate ? new Date(r.createdDate).toLocaleDateString(lang) : '';
  return (
    <Card testID={`review-${r.id}`}>
      <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 8 }}>
        <Stars value={r.rating} />
        <AppText variant="caption" muted>
          {[mine ? r.itemName : r.author, date].filter(Boolean).join(' · ')}
        </AppText>
      </View>
      <View style={{ flexDirection: 'row', gap: 8 }}>
        {r.boughtAgain && <AppText variant="caption" color={theme.colors.primary}>{t('rv.boughtAgain')}</AppText>}
        {r.edited && <AppText variant="caption" muted>{t('rv.edited')}</AppText>}
      </View>
      <AppText selectable>{r.content ?? ''}</AppText>
      {mine && r.status === 'HIDDEN' && (
        <AppText testID={`review-${r.id}-hidden`} variant="caption" color={theme.colors.danger}>
          {t('rv.hidden', { reason: r.hideReason ?? '-' })}
        </AppText>
      )}
      {children}
    </Card>
  );
}
