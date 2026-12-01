// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { LANGUAGES, languageStore, useLanguage, useT, type Language } from '@terp/i18n';
import { AppText, Button } from '@terp/ui';
import { View } from 'react-native';

const NAMES: Record<Language, string> = { vi: 'Tiếng Việt', en: 'English', ko: '한국어' };

/** vi / en / ko picker; the current language is the filled button. Language names are shown in their own language. */
export function LanguageSwitch() {
  const t = useT();
  const lang = useLanguage();
  return (
    <View style={{ gap: 8 }}>
      <AppText variant="label">{t('settings.language')}</AppText>
      <View style={{ flexDirection: 'row', gap: 8 }}>
        {LANGUAGES.map((l) => (
          <Button
            key={l}
            testID={`lang-${l}`}
            title={NAMES[l]}
            variant={l === lang ? 'primary' : 'secondary'}
            accessibilityState={{ selected: l === lang }}
            onPress={() => languageStore.set(l)}
            style={{ flex: 1 }}
          />
        ))}
      </View>
    </View>
  );
}
