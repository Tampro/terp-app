import { zodResolver } from '@hookform/resolvers/zod';
import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { useForm } from 'react-hook-form';

import { FormField } from '@/components/form-field';
import { ApiError } from '@/lib/api';
import { getForgotSchema, type TForgotSchema } from '@/lib/schemas';
import { AuthFlowApi } from '@/services/staff.service';

/**
 * Always answers "sent" (the backend never says whether the e-mail exists). The link in the e-mail opens the web reset
 * page for now: a mobile deep link for it needs a backend base-URL setting (plan §5.8).
 */
export default function ForgotPassword() {
  const t = useT();
  const theme = useTheme();
  const [sentTo, setSentTo] = useState<string>();
  const [error, setError] = useState('');
  const form = useForm<TForgotSchema>({
    resolver: zodResolver(getForgotSchema(t)),
    mode: 'onTouched',
    defaultValues: { email: '' },
  });

  const submit = form.handleSubmit(async ({ email }) => {
    setError('');
    try {
      await AuthFlowApi.forgotPassword(email.trim());
      setSentTo(email.trim());
    } catch (e) {
      setError(e instanceof ApiError ? e.message : String(e));
    }
  });

  return (
    <Screen scroll testID="forgot-screen">
      <AppText muted>{t('auth.forgotHint')}</AppText>
      {sentTo ? (
        <Card testID="forgot-sent">
          <AppText>{t('auth.forgotSent', { email: sentTo })}</AppText>
        </Card>
      ) : (
        <>
          <FormField
            control={form.control}
            name="email"
            testID="forgot-email"
            label={t('common.email')}
            keyboardType="email-address"
            autoCapitalize="none"
            autoComplete="email"
            textContentType="emailAddress"
            onSubmitEditing={() => submit()}
          />
          {!!error && (
            <AppText testID="forgot-error" color={theme.colors.danger}>
              {error}
            </AppText>
          )}
          <Button testID="forgot-submit" title={t('auth.forgotSend')} onPress={submit} />
        </>
      )}
      <Button testID="forgot-back" variant="ghost" title={t('common.backToLogin')} onPress={() => router.back()} />
    </Screen>
  );
}
