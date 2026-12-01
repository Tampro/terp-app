import { zodResolver } from '@hookform/resolvers/zod';
import { useT } from '@terp/i18n';
import { AppText, Button, Screen, useTheme } from '@terp/ui';
import { Redirect } from 'expo-router';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';

import { FormField } from '@/components/form-field';
import { ApiError } from '@/lib/api';
import { pendingLogin } from '@/lib/pending-login';
import { getInitialPasswordSchema, type TInitialPasswordSchema } from '@/lib/schemas';
import { session } from '@/lib/session';
import { AuthFlowApi } from '@/services/staff.service';

/** AUTH_004 hand-off: replaces the temporary password, then signs in with the returned tokens. */
export default function InitialPassword() {
  const t = useT();
  const theme = useTheme();
  const [pending] = useState(() => pendingLogin.get());
  const [error, setError] = useState('');
  const form = useForm<TInitialPasswordSchema>({
    resolver: zodResolver(getInitialPasswordSchema(t)),
    mode: 'onTouched',
    defaultValues: { newPassword: '', confirmPassword: '' },
  });

  // the temporary password never outlives this screen
  useEffect(() => () => pendingLogin.clear(), []);

  if (!pending) return <Redirect href="/login" />;

  const submit = form.handleSubmit(async ({ newPassword }) => {
    setError('');
    try {
      await AuthFlowApi.initialPassword(pending.username, pending.password, newPassword);
      pendingLogin.clear();
      await session.signedIn();
    } catch (e) {
      setError(e instanceof ApiError ? e.message : String(e));
    }
  });

  return (
    <Screen scroll testID="initial-password-screen">
      <AppText variant="title">{t('auth.initialTitle')}</AppText>
      <AppText muted>{t('auth.initialHint')}</AppText>
      <AppText variant="label">{pending.username}</AppText>
      <FormField
        control={form.control}
        name="newPassword"
        testID="initial-new"
        label={t('auth.newPassword')}
        secureTextEntry
        autoComplete="new-password"
        textContentType="newPassword"
      />
      <FormField
        control={form.control}
        name="confirmPassword"
        testID="initial-confirm"
        label={t('common.confirmPassword')}
        secureTextEntry
        autoComplete="new-password"
        textContentType="newPassword"
        onSubmitEditing={() => submit()}
      />
      {!!error && (
        <AppText testID="initial-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="initial-submit" title={t('auth.setPassword')} onPress={submit} />
    </Screen>
  );
}
