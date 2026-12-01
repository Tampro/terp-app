import { useT } from '@terp/i18n';
import { AppText, Button, Screen } from '@terp/ui';
import { useState } from 'react';
import { Platform } from 'react-native';
import { WebView } from 'react-native-webview';

// PoC of the Smartro HYB step: the PG page runs in a WebView and redirects to a return URL,
// which the app intercepts instead of loading. A local HTML page stands in for the PG (its text is test data, not UI).
const RETURN_PREFIX = 'https://shop.terp.local/pay/return';
const FAKE_PG = `<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
<body style="font-family:sans-serif;padding:16px">
<h3>Cổng thanh toán (giả lập)</h3><p>Đơn ZZ-0001 · ₩12,000</p>
<p><a href="${RETURN_PREFIX}?result=APPROVED&orderNo=ZZ-0001">Thanh toán</a></p>
<p><a href="${RETURN_PREFIX}?result=CANCEL&orderNo=ZZ-0001">Huỷ</a></p></body>`;

export default function Pay() {
  const t = useT();
  const [outcome, setOutcome] = useState<string | null>(null);
  const [attempt, setAttempt] = useState(0);

  if (Platform.OS === 'web')
    return (
      <Screen>
        <AppText>{t('pay.webOnly')}</AppText>
      </Screen>
    );

  if (outcome)
    return (
      <Screen>
        <AppText>{t('pay.intercepted')}</AppText>
        <AppText testID="pay-outcome" selectable>
          {outcome}
        </AppText>
        <AppText muted>{t('pay.nextStep')}</AppText>
        <Button
          testID="pay-retry"
          title={t('pay.retry')}
          onPress={() => {
            setOutcome(null);
            setAttempt((a) => a + 1);
          }}
        />
      </Screen>
    );

  return (
    <WebView
      testID="pay-webview"
      key={attempt}
      originWhitelist={['*']}
      source={{ html: FAKE_PG }}
      onShouldStartLoadWithRequest={(req) => {
        if (req.url.startsWith(RETURN_PREFIX)) {
          setOutcome(req.url);
          return false;
        }
        return true;
      }}
    />
  );
}

