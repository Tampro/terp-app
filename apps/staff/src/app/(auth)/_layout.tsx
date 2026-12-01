import { useT } from '@terp/i18n';
import { Stack } from 'expo-router';

export default function AuthLayout() {
  const t = useT();
  return (
    <Stack>
      <Stack.Screen name="login" options={{ title: t('app.staff.title') }} />
      <Stack.Screen name="initial-password" options={{ title: t('auth.initialTitle') }} />
      <Stack.Screen name="forgot-password" options={{ title: t('auth.forgotTitle') }} />
    </Stack>
  );
}
