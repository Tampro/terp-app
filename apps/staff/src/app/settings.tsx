import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Screen, type ModePreference } from '@terp/ui';
import { Stack } from 'expo-router';
import { View } from 'react-native';

import { LanguageSwitch } from '@/components/language-switch';
import { preferences, useThemeMode } from '@/lib/preferences';

const LABEL: Record<ModePreference, TranslationKey> = {
  system: 'settings.theme.system',
  light: 'settings.theme.light',
  dark: 'settings.theme.dark',
};

/** S-18: language + appearance. Without a pick, the company brand's mode applies (then the phone's). */
export default function Settings() {
  const t = useT();
  const mode = useThemeMode();
  return (
    <Screen scroll testID="settings-screen">
      <Stack.Screen options={{ title: t('me.settings') }} />
      <LanguageSwitch />
      <AppText variant="label">{t('settings.theme')}</AppText>
      <View style={{ flexDirection: 'row', gap: 8 }}>
        {preferences.MODES.map((m) => (
          <Button
            key={m}
            testID={`theme-${m}`}
            title={t(LABEL[m])}
            variant={m === mode ? 'primary' : 'secondary'}
            accessibilityState={{ selected: m === mode }}
            onPress={() => preferences.setThemeMode(m)}
            style={{ flex: 1 }}
          />
        ))}
      </View>
    </Screen>
  );
}
