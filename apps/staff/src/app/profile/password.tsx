import { zodResolver } from '@hookform/resolvers/zod';
import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, useTheme } from '@terp/ui';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { Alert } from 'react-native';
import { useForm } from 'react-hook-form';

import { FormField } from '@/components/form-field';
import { ApiError } from '@/lib/api';
import { getChangePasswordSchema, type TChangePasswordSchema } from '@/lib/schemas';
import { session } from '@/lib/session';
import { MeApi } from '@/services/staff.service';

/** Change password (S-02). The backend ends every session afterwards, so the app signs out and says why. */
export default function ChangePassword() {
  const t = useT();
  const theme = useTheme();
  const [error, setError] = useState('');
  const form = useForm<TChangePasswordSchema>({
    resolver: zodResolver(getChangePasswordSchema(t)),
    mode: 'onTouched',
    defaultValues: { currentPassword: '', newPassword: '', confirmPassword: '' },
  });

  const submit = form.handleSubmit(async (v) => {
    setError('');
    try {
      await MeApi.changePassword(v.currentPassword, v.newPassword, v.confirmPassword);
      form.reset();
      Alert.alert(t('me.password'), t('pw.changed'));
      await session.signOut();
    } catch (e) {
      setError(e instanceof ApiError ? e.message : String(e));
    }
  });

  return (
    <Screen scroll testID="password-screen">
      <Stack.Screen options={{ title: t('me.password') }} />
      <Card>
        <AppText muted>{t('pw.note')}</AppText>
      </Card>
      <FormField
        control={form.control}
        name="currentPassword"
        testID="pw-current"
        label={t('pw.current')}
        secureTextEntry
        autoComplete="current-password"
        textContentType="password"
      />
      <FormField
        control={form.control}
        name="newPassword"
        testID="pw-new"
        label={t('auth.newPassword')}
        secureTextEntry
        autoComplete="new-password"
        textContentType="newPassword"
      />
      <FormField
        control={form.control}
        name="confirmPassword"
        testID="pw-confirm"
        label={t('common.confirmPassword')}
        secureTextEntry
        autoComplete="new-password"
        textContentType="newPassword"
        onSubmitEditing={() => submit()}
      />
      {!!error && (
        <AppText testID="pw-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="pw-submit" title={t('me.password')} onPress={submit} />
    </Screen>
  );
}
