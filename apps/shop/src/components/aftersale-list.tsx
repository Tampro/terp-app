import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, useTheme } from '@terp/ui';
import { router, useFocusEffect } from 'expo-router';
import { useCallback } from 'react';
import { View } from 'react-native';

import { formatWon } from '@/lib/money';
import { useLoad } from '@/lib/use-load';
import { AftersaleApi } from '@/services/aftersale.service';

/** Return / exchange requests of a delivered order + the two request buttons (C-12a). Reloaded when the screen regains focus. */
export function AftersaleSection({ orderNo }: { orderNo: string }) {
  const t = useT();
  const theme = useTheme();
  const data = useLoad(async () => {
    const [returns, exchanges] = await Promise.all([
      AftersaleApi.returns(orderNo).catch(() => []),
      AftersaleApi.exchanges(orderNo).catch(() => []),
    ]);
    return { returns, exchanges };
  }, [orderNo]);
  const reload = data.reload;
  useFocusEffect(
    useCallback(() => {
      void reload();
    }, [reload]),
  );

  const returns = data.data?.returns ?? [];
  const exchanges = data.data?.exchanges ?? [];
  const open = (kind: 'return' | 'exchange') => router.push({ pathname: '/orders/aftersale', params: { orderNo, kind } });

  return (
    <View style={{ gap: 8 }} testID="aftersale-section">
      <View style={{ flexDirection: 'row', gap: 8 }}>
        <Button testID="order-return" variant="secondary" title={t('as.return')} onPress={() => open('return')} style={{ flex: 1 }} />
        <Button testID="order-exchange" variant="secondary" title={t('as.exchange')} onPress={() => open('exchange')} style={{ flex: 1 }} />
      </View>
      {(returns.length > 0 || exchanges.length > 0) && <AppText variant="label">{t('as.myRequests')}</AppText>}
      {returns.map((r) => (
        <Card key={`r-${r.id}`} testID={`return-${r.returnNo}`}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <AppText variant="label">
              {t('as.return')} · {r.returnNo}
            </AppText>
            <AppText variant="caption">{r.status ? t(`as.st.${r.status}` as TranslationKey) : '-'}</AppText>
          </View>
          <AppText variant="caption" muted>
            {(r.lines ?? []).map((l) => `${l.name} × ${l.quantity}`).join(', ')}
          </AppText>
          <AppText variant="caption">{t('as.refund', { amount: formatWon(r.refundAmount), fee: formatWon(r.pickupFee) })}</AppText>
          {!!r.rejectNote && <AppText variant="caption" color={theme.colors.danger}>{t('as.rejected', { note: r.rejectNote })}</AppText>}
        </Card>
      ))}
      {exchanges.map((x) => (
        <Card key={`x-${x.id}`} testID={`exchange-${x.exchangeNo}`}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <AppText variant="label">
              {t('as.exchange')} · {x.exchangeNo}
            </AppText>
            <AppText variant="caption">{x.status ? t(`as.st.${x.status}` as TranslationKey) : '-'}</AppText>
          </View>
          <AppText variant="caption" muted>
            {(x.lines ?? []).map((l) => `${l.name} × ${l.quantity}`).join(', ')}
          </AppText>
          {!!x.rejectNote && <AppText variant="caption" color={theme.colors.danger}>{t('as.rejected', { note: x.rejectNote })}</AppText>}
        </Card>
      ))}
    </View>
  );
}
