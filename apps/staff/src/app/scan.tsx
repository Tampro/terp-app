import { useT } from '@terp/i18n';
import { AppText, Button, Screen } from '@terp/ui';
import { BarcodeScanningResult, CameraView, useCameraPermissions } from 'expo-camera';
import { useIsFocused } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

export default function Scan() {
  const t = useT();
  const [permission, requestPermission] = useCameraPermissions();
  const [result, setResult] = useState<BarcodeScanningResult | null>(null);
  const focused = useIsFocused(); // only one camera preview may be active at a time

  if (!permission) return <View />;
  if (!permission.granted)
    return (
      <Screen>
        <AppText>{t('scan.needPermission')}</AppText>
        <Button testID="scan-allow" title={t('scan.allow')} onPress={requestPermission} />
      </Screen>
    );

  return (
    <View style={{ flex: 1 }}>
      {focused && !result && (
        <CameraView
          style={{ flex: 1 }}
          facing="back"
          barcodeScannerSettings={{ barcodeTypes: ['qr', 'ean13', 'code128'] }}
          onBarcodeScanned={setResult}
        />
      )}
      {result && (
        <Screen>
          <AppText>{t('scan.type', { type: result.type })}</AppText>
          <AppText testID="scan-result" selectable>
            {t('scan.data', { data: result.data })}
          </AppText>
          <Button testID="scan-again" title={t('scan.again')} onPress={() => setResult(null)} />
        </Screen>
      )}
    </View>
  );
}
