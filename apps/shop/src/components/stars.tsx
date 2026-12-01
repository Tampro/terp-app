import { useT } from '@terp/i18n';
import { AppText, useTheme } from '@terp/ui';
import { Pressable, View } from 'react-native';

/** Read-only rating as ★★★★☆. */
export function Stars({ value, testID }: { value?: number; testID?: string }) {
  const theme = useTheme();
  const n = Math.max(0, Math.min(5, Math.round(value ?? 0)));
  return (
    <AppText color={theme.colors.warning} testID={testID} accessibilityLabel={`${n}/5`}>
      {'★'.repeat(n)}
      {'☆'.repeat(5 - n)}
    </AppText>
  );
}

/** Rating picker: five buttons `${testID}-1..5`. */
export function StarPicker({ value, onChange, testID }: { value: number; onChange: (n: number) => void; testID: string }) {
  const t = useT();
  const theme = useTheme();
  return (
    <View style={{ flexDirection: 'row', gap: 4 }} testID={testID}>
      {[1, 2, 3, 4, 5].map((n) => (
        <Pressable
          key={n}
          testID={`${testID}-${n}`}
          accessibilityRole="button"
          accessibilityLabel={t('rv.stars', { n })}
          accessibilityState={{ selected: n === value }}
          hitSlop={6}
          onPress={() => onChange(n)}>
          <AppText variant="title" color={n <= value ? theme.colors.warning : theme.colors.textMuted}>
            {n <= value ? '★' : '☆'}
          </AppText>
        </Pressable>
      ))}
    </View>
  );
}
