import { useRef, useState, type ComponentRef, type ReactNode, type Ref } from 'react';
import {
  ActivityIndicator,
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  type PressableProps,
  type StyleProp,
  type TextInputProps,
  type TextProps,
  type TextStyle,
  type ViewProps,
  type ViewStyle,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { touchTarget } from './theme';
import { useTheme } from './theme-provider';

// ---------------------------------------------------------------- Text

type TextVariant = 'title' | 'subtitle' | 'body' | 'caption' | 'label';

export function AppText({
  variant = 'body',
  muted,
  color,
  style,
  ...props
}: TextProps & { variant?: TextVariant; muted?: boolean; color?: string }) {
  const t = useTheme();
  const v: Record<TextVariant, TextStyle> = {
    title: { fontSize: t.fontSize.xl, fontWeight: '700' },
    subtitle: { fontSize: t.fontSize.lg, fontWeight: '600' },
    body: { fontSize: t.fontSize.md },
    caption: { fontSize: t.fontSize.sm },
    label: { fontSize: t.fontSize.sm, fontWeight: '600' },
  };
  // {...props} first, style last (course rule #15)
  return <Text {...props} style={[{ color: color ?? (muted ? t.colors.textMuted : t.colors.text) }, v[variant], style]} />;
}

// ---------------------------------------------------------------- Button

export type ButtonVariant = 'primary' | 'secondary' | 'ghost' | 'danger';

export interface ButtonProps extends Omit<PressableProps, 'onPress' | 'children' | 'style'> {
  title: string;
  /** May return a promise: the button shows a spinner and ignores presses until it settles. */
  onPress?: () => void | Promise<unknown>;
  variant?: ButtonVariant;
  loading?: boolean;
  style?: StyleProp<ViewStyle>;
}

/**
 * Runs `onPress`; while a returned promise is pending, `pending` is true and further presses are ignored.
 * A rejection only resets the guard: the caller shows its own error (services never toast).
 */
export function useAsyncPress(onPress?: () => void | Promise<unknown>) {
  const [pending, setPending] = useState(false);
  const busyRef = useRef(false);
  async function press() {
    if (busyRef.current || !onPress) return;
    const r = onPress();
    if (!r || typeof (r as Promise<unknown>).then !== 'function') return;
    busyRef.current = true;
    setPending(true);
    try {
      await r;
    } catch {
      // handled by the caller
    } finally {
      busyRef.current = false;
      setPending(false);
    }
  }
  return { pending, press };
}

/** Disabled + spinner while busy, never hidden (rule #13); a second press during a pending onPress is ignored. */
export function Button({ title, onPress, variant = 'primary', loading, disabled, style, ...props }: ButtonProps) {
  const t = useTheme();
  const { pending, press } = useAsyncPress(onPress);
  const busy = loading || pending;
  const off = disabled || busy;

  const fill: Record<ButtonVariant, { bg: string; fg: string; border: string }> = {
    primary: { bg: t.colors.primary, fg: t.colors.onPrimary, border: t.colors.primary },
    secondary: { bg: t.colors.surface, fg: t.colors.text, border: t.colors.border },
    ghost: { bg: 'transparent', fg: t.colors.primary, border: 'transparent' },
    danger: { bg: t.colors.danger, fg: t.colors.onDanger, border: t.colors.danger },
  };
  const c = fill[variant];

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ disabled: !!off, busy: !!busy }}
      {...props}
      disabled={off}
      onPress={off ? undefined : press}
      style={({ pressed }) => [
        s.button,
        { backgroundColor: c.bg, borderColor: c.border, borderRadius: t.radius.md, opacity: off ? 0.5 : pressed ? 0.85 : 1 },
        style,
      ]}>
      {busy ? (
        <ActivityIndicator color={c.fg} />
      ) : (
        <Text style={{ color: c.fg, fontSize: t.fontSize.md, fontWeight: '600' }}>{title}</Text>
      )}
    </Pressable>
  );
}

// ---------------------------------------------------------------- TextField

export interface TextFieldProps extends TextInputProps {
  label?: string;
  /** Field error (zod / backend `errors[]`): red border + message under the field. */
  error?: string;
  hint?: string;
}

/** React 19: `ref` is a plain prop (no forwardRef). */
export function TextField({
  label,
  error,
  hint,
  style,
  testID,
  editable = true,
  ref,
  ...props
}: TextFieldProps & { ref?: Ref<ComponentRef<typeof TextInput>> }) {
  const t = useTheme();
  const [focused, setFocused] = useState(false);
  const borderColor = error ? t.colors.danger : focused ? t.colors.primary : t.colors.border;
  return (
    <View style={s.field}>
      {!!label && <AppText variant="label">{label}</AppText>}
      <TextInput
        ref={ref}
        testID={testID}
        placeholderTextColor={t.colors.textMuted}
        accessibilityLabel={label}
        accessibilityState={{ disabled: !editable }}
        editable={editable}
        {...props}
        onFocus={(e) => {
          setFocused(true);
          props.onFocus?.(e);
        }}
        onBlur={(e) => {
          setFocused(false);
          props.onBlur?.(e);
        }}
        style={[
          s.input,
          {
            borderColor,
            borderRadius: t.radius.md,
            color: t.colors.text,
            backgroundColor: editable ? t.colors.surface : t.colors.surfaceMuted,
            fontSize: t.fontSize.md,
          },
          style,
        ]}
      />
      {error ? (
        <AppText variant="caption" color={t.colors.danger} testID={testID ? `${testID}-error` : undefined}>
          {error}
        </AppText>
      ) : hint ? (
        <AppText variant="caption" muted>
          {hint}
        </AppText>
      ) : null}
    </View>
  );
}

// ---------------------------------------------------------------- Layout

/** Safe-area page with the theme background; `scroll` adds a keyboard-aware ScrollView. */
export function Screen({
  children,
  scroll,
  padded = true,
  style,
  testID,
}: {
  children: ReactNode;
  scroll?: boolean;
  padded?: boolean;
  style?: StyleProp<ViewStyle>;
  testID?: string;
}) {
  const t = useTheme();
  const inner = [padded && { padding: t.spacing.lg, gap: t.spacing.md }, style];
  return (
    <SafeAreaView edges={['bottom', 'left', 'right']} style={{ flex: 1, backgroundColor: t.colors.background }} testID={testID}>
      <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        {scroll ? (
          <ScrollView contentContainerStyle={inner} keyboardShouldPersistTaps="handled">
            {children}
          </ScrollView>
        ) : (
          <View style={[{ flex: 1 }, inner]}>{children}</View>
        )}
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

export function Card({ style, ...props }: ViewProps) {
  const t = useTheme();
  return (
    <View
      {...props}
      style={[
        { backgroundColor: t.colors.surface, borderColor: t.colors.border, borderWidth: StyleSheet.hairlineWidth },
        { borderRadius: t.radius.lg, padding: t.spacing.lg, gap: t.spacing.sm },
        style,
      ]}
    />
  );
}

// ---------------------------------------------------------------- States

export function Loading({ testID = 'state-loading' }: { testID?: string }) {
  const t = useTheme();
  return (
    <View style={s.center} testID={testID}>
      <ActivityIndicator color={t.colors.primary} size="large" />
    </View>
  );
}

export function EmptyView({ title, message, testID = 'state-empty' }: { title: string; message?: string; testID?: string }) {
  return (
    <View style={s.center} testID={testID}>
      <AppText variant="subtitle">{title}</AppText>
      {!!message && (
        <AppText muted style={s.centerText}>
          {message}
        </AppText>
      )}
    </View>
  );
}

/** Error state with the backend message (already localized) and an optional retry. */
export function ErrorView({
  message,
  onRetry,
  retryLabel,
  testID = 'state-error',
}: {
  message: string;
  onRetry?: () => void | Promise<unknown>;
  retryLabel?: string;
  testID?: string;
}) {
  const t = useTheme();
  return (
    <View style={s.center} testID={testID}>
      <AppText color={t.colors.danger} style={s.centerText}>
        {message}
      </AppText>
      {onRetry && retryLabel ? (
        <Button title={retryLabel} variant="secondary" onPress={onRetry} testID={`${testID}-retry`} />
      ) : null}
    </View>
  );
}

const s = StyleSheet.create({
  button: {
    minHeight: touchTarget,
    paddingHorizontal: 16,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
  },
  field: { gap: 6 },
  input: { minHeight: touchTarget, borderWidth: 1, paddingHorizontal: 12, paddingVertical: 10 },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24, gap: 12 },
  centerText: { textAlign: 'center' },
});
