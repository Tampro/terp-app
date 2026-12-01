import { zodResolver } from '@hookform/resolvers/zod';
import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, useTheme } from '@terp/ui';
import { Link, router } from 'expo-router';
import { useState } from 'react';
import { useForm } from 'react-hook-form';

import { FormField } from '@/components/form-field';
import { LanguageSwitch } from '@/components/language-switch';
import { errorText } from '@/lib/errors';
import { ApiError, AuthApi } from '@/lib/api';
import { pendingLogin } from '@/lib/pending-login';
import { getLoginSchema, type TLoginSchema } from '@/lib/schemas';
import { session, useSession } from '@/lib/session';

export default function Login() {
  const t = useT();
  const theme = useTheme();
  const { notice } = useSession();
  const [error, setError] = useState('');
  const form = useForm<TLoginSchema>({
    resolver: zodResolver(getLoginSchema(t)),
    mode: 'onTouched',
    defaultValues: { username: '', password: '' },
  });

  const submit = form.handleSubmit(async ({ username, password }) => {
    setError('');
    try {
      await AuthApi.login(username.trim(), password);
      form.reset({ username: username.trim(), password: '' });
      await session.signedIn(); // the protected stack switches to the tabs by itself
    } catch (e) {
      if (e instanceof ApiError && e.code === 'AUTH_004') {
        // temporary password: keep both in memory only and ask for a new password
        pendingLogin.set(username.trim(), password);
        form.setValue('password', '');
        router.push('/initial-password');
        return;
      }
      setError(errorText(e, t));
    }
  });

  return (
    <Screen scroll testID="login-screen">
      <AppText variant="title">{t('login.title')}</AppText>
      <AppText muted>{t('login.subtitle')}</AppText>
      {notice === 'expired' && (
        <Card testID="login-expired">
          <AppText>{t('auth.sessionExpired')}</AppText>
        </Card>
      )}
      <FormField
        control={form.control}
        name="username"
        testID="login-username"
        label={t('auth.usernameLabel')}
        autoCapitalize="none"
        autoCorrect={false}
        autoComplete="username"
        textContentType="username"
        returnKeyType="next"
      />
      <FormField
        control={form.control}
        name="password"
        testID="login-password"
        label={t('common.password')}
        secureTextEntry
        autoComplete="current-password"
        textContentType="password"
        returnKeyType="go"
        onSubmitEditing={() => submit()}
      />
      {!!error && (
        <AppText testID="login-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="login-submit" title={t('login.submit')} onPress={submit} />
      <Link testID="login-forgot" href="/forgot-password" style={{ color: theme.colors.primary, paddingVertical: 8 }}>
        {t('login.forgot')}
      </Link>
      <LanguageSwitch />
    </Screen>
  );
}
