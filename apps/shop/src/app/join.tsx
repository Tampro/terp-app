import { useT } from '@terp/i18n';
import { AppText, Button, Screen, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { customer } from '@/lib/customer';
import { errorText } from '@/lib/errors';

function Check({ checked, onToggle, label, testID }: { checked: boolean; onToggle: () => void; label: string; testID: string }) {
  const theme = useTheme();
  return (
    <Pressable
      testID={testID}
      accessibilityRole="checkbox"
      accessibilityState={{ checked }}
      onPress={onToggle}
      style={{ flexDirection: 'row', gap: 12, alignItems: 'center', paddingVertical: 10 }}>
      <View
        style={{
          width: 24,
          height: 24,
          borderRadius: 6,
          borderWidth: 2,
          borderColor: checked ? theme.colors.primary : theme.colors.border,
          backgroundColor: checked ? theme.colors.primary : 'transparent',
        }}
      />
      <AppText style={{ flex: 1 }}>{label}</AppText>
    </Pressable>
  );
}

/** C-02 join the shop: terms + privacy required (MEM_005), marketing optional, versions sent with the consent. */
export default function Join() {
  const t = useT();
  const theme = useTheme();
  const [terms, setTerms] = useState(false);
  const [privacy, setPrivacy] = useState(false);
  const [marketing, setMarketing] = useState(false);
  const [error, setError] = useState('');

  async function join() {
    setError('');
    try {
      await customer.join(marketing);
      router.back();
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="join-screen">
      <AppText variant="title">{t('shop.join.title')}</AppText>
      <Check testID="join-terms" checked={terms} onToggle={() => setTerms((v) => !v)} label={t('shop.join.terms')} />
      <Check testID="join-privacy" checked={privacy} onToggle={() => setPrivacy((v) => !v)} label={t('shop.join.privacy')} />
      <Check testID="join-marketing" checked={marketing} onToggle={() => setMarketing((v) => !v)} label={t('shop.join.marketing')} />
      {!!error && (
        <AppText testID="join-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="join-submit" title={t('shop.join.submit')} onPress={join} disabled={!terms || !privacy} />
      <Button testID="join-later" variant="ghost" title={t('shop.join.later')} onPress={() => router.back()} />
    </Screen>
  );
}
