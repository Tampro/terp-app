import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, ErrorView, Loading, Screen, TextField, useTheme } from '@terp/ui';
import { router, Stack, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { MemberGate } from '@/components/member-gate';
import { Segmented } from '@/components/segmented';
import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { AftersaleApi, pickedLines, type AftersaleReason } from '@/services/aftersale.service';
import { OrderApi } from '@/services/order.service';

/**
 * C-12a return or exchange request for a delivered order: pick items + quantities (≤ ordered − cancelled; the backend
 * also subtracts earlier returns: RET_003 / EXC_002), a reason (change of mind = pick-up fee; refused for exchanges) and a note.
 */
export default function Aftersale() {
  return (
    <MemberGate>
      <AftersaleForm />
    </MemberGate>
  );
}

function AftersaleForm() {
  const t = useT();
  const theme = useTheme();
  const params = useLocalSearchParams<{ orderNo?: string; kind?: string }>();
  const orderNo = typeof params.orderNo === 'string' ? params.orderNo : '';
  const kind = params.kind === 'exchange' ? 'exchange' : 'return';
  const order = useLoad(() => OrderApi.get(orderNo), [orderNo]);
  const reasons: AftersaleReason[] = kind === 'exchange' ? ['DEFECT', 'WRONG_ITEM'] : ['CHANGE_OF_MIND', 'DEFECT', 'WRONG_ITEM'];
  const [reason, setReason] = useState<AftersaleReason>(reasons[0]);
  const [picked, setPicked] = useState<Record<string, number>>({});
  const [note, setNote] = useState('');
  const [error, setError] = useState('');

  if (order.loading) return <Loading />;
  if (order.error || !order.data) return <ErrorView message={errorText(order.error, t)} onRetry={order.reload} retryLabel={t('state.retry')} />;
  const o = order.data;

  async function submit() {
    setError('');
    const lines = pickedLines(o, picked);
    if (lines.length === 0) return setError(t('as.pickOne'));
    try {
      const form = { reason, note: note.trim() || undefined, lines };
      if (kind === 'exchange') await AftersaleApi.requestExchange(orderNo, form);
      else await AftersaleApi.requestReturn(orderNo, form);
      router.back();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="aftersale-screen">
      <Stack.Screen options={{ title: t(kind === 'exchange' ? 'as.exchangeTitle' : 'as.returnTitle') }} />
      <AppText muted>{t('as.window')}</AppText>
      <AppText variant="label">{t('as.reason')}</AppText>
      <Segmented
        testID="as-reason"
        value={reason}
        onChange={setReason}
        options={reasons.map((r) => ({ key: r, label: t(`as.reason.${r}` as TranslationKey) }))}
      />
      <AppText variant="caption" muted>
        {t(kind === 'exchange' ? 'as.exchangeNote' : 'as.feeNote')}
      </AppText>
      <AppText variant="label">{t('as.pickItems')}</AppText>
      {(o.lines ?? []).map((l) => {
        const id = l.itemId ?? '';
        const max = Math.max(0, (l.quantity ?? 0) - (l.cancelledQuantity ?? 0));
        const q = picked[id] ?? 0;
        return (
          <Card key={id} testID={`as-line-${id}`}>
            <AppText>{l.name ?? '-'}</AppText>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
              <Button testID={`as-line-${id}-minus`} variant="secondary" title="−" disabled={q <= 0} onPress={() => setPicked((p) => ({ ...p, [id]: Math.max(0, q - 1) }))} style={{ width: 52 }} />
              <AppText testID={`as-line-${id}-qty`} style={{ minWidth: 48, textAlign: 'center' }}>
                {q} / {max}
              </AppText>
              <Button testID={`as-line-${id}-plus`} variant="secondary" title="+" disabled={q >= max} onPress={() => setPicked((p) => ({ ...p, [id]: Math.min(max, q + 1) }))} style={{ width: 52 }} />
            </View>
          </Card>
        );
      })}
      <TextField testID="as-note" label={t('as.note')} value={note} onChangeText={setNote} maxLength={500} multiline />
      {!!error && (
        <AppText testID="as-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="as-submit" title={t('as.submit')} onPress={submit} />
    </Screen>
  );
}
