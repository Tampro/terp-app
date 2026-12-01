// Copied from apps/staff (same code). TODO: move the shared hooks / components to a package once both apps settle.
import { Button } from '@terp/ui';
import { View } from 'react-native';

/** Two or three tabs as buttons; the selected one is filled. */
export function Segmented<K extends string>({
  value,
  options,
  onChange,
  testID,
}: {
  value: K;
  options: { key: K; label: string }[];
  onChange: (k: K) => void;
  testID?: string;
}) {
  return (
    <View style={{ flexDirection: 'row', gap: 8 }} testID={testID}>
      {options.map((o) => (
        <Button
          key={o.key}
          testID={testID ? `${testID}-${o.key}` : undefined}
          title={o.label}
          variant={o.key === value ? 'primary' : 'secondary'}
          accessibilityState={{ selected: o.key === value }}
          onPress={() => onChange(o.key)}
          style={{ flex: 1 }}
        />
      ))}
    </View>
  );
}
