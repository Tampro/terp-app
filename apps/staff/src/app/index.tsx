import { useT } from '@terp/i18n';
import { AppText, Button, Card, Loading, Screen, TextField, useTheme } from '@terp/ui';
import { Link } from 'expo-router';
import { useEffect, useState } from 'react';

import { LanguageSwitch } from '@/components/language-switch';
import { api, ApiError, AuthApi, type Me } from '@/lib/api';

export default function Home() {
  const theme = useTheme();
  const t = useT();
  const [me, setMe] = useState<Me | null>(null);
  const [restoring, setRestoring] = useState(true);
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const user = (await api.storage.get()) ? await AuthApi.me().catch(() => null) : null;
      if (cancelled) return;
      setMe(user);
      setRestoring(false);
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  /** Returns a promise: the button shows its spinner and ignores a second press meanwhile. */
  async function login() {
    setError('');
    try {
      await AuthApi.login(username.trim(), password);
      setPassword('');
      setMe(await AuthApi.me());
    } catch (e) {
      setError(e instanceof ApiError ? `${e.code ?? e.status}: ${e.message}` : String(e));
    }
  }

  if (restoring) return <Loading />;

  if (!me)
    return (
      <Screen scroll>
        <AppText variant="title">{t('login.title')}</AppText>
        <AppText muted>{t('login.subtitle')}</AppText>
        <TextField
          testID="login-username"
          label={t('auth.usernameLabel')}
          autoCapitalize="none"
          autoCorrect={false}
          textContentType="username"
          value={username}
          onChangeText={setUsername}
        />
        <TextField
          testID="login-password"
          label={t('common.password')}
          secureTextEntry
          textContentType="password"
          value={password}
          onChangeText={setPassword}
          onSubmitEditing={() => username && password && login()}
        />
        {!!error && (
          <AppText testID="login-error" color={theme.colors.danger}>
            {error}
          </AppText>
        )}
        <Button testID="login-submit" title={t('login.submit')} onPress={login} disabled={!username || !password} />
        <LanguageSwitch />
      </Screen>
    );

  return (
    <Screen scroll>
      <Card>
        <AppText testID="home-name" variant="title">
          {me.fullName ?? me.username}
        </AppText>
        {!!me.email && <AppText muted>{me.email}</AppText>}
        <AppText>{t('home.roles', { roles: me.roles?.join(', ') || '-' })}</AppText>
        <AppText>{t('home.permissions', { n: me.permissions?.length ?? 0 })}</AppText>
      </Card>
      <Link testID="home-scan" href="/scan" style={{ color: theme.colors.primary, fontSize: theme.fontSize.md, paddingVertical: 8 }}>
        → {t('home.scan')}
      </Link>
      <Link testID="home-pay" href="/pay" style={{ color: theme.colors.primary, fontSize: theme.fontSize.md, paddingVertical: 8 }}>
        → {t('home.pay')}
      </Link>
      <Button
        testID="home-logout"
        variant="secondary"
        title={t('menu.logout')}
        onPress={async () => {
          await AuthApi.logout();
          setMe(null);
        }}
      />
      <LanguageSwitch />
    </Screen>
  );
}
