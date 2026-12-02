import { useLanguage, useT } from '@terp/i18n';
import { AppText, Button, Card, Screen, useTheme } from '@terp/ui';
import Constants, { ExecutionEnvironment } from 'expo-constants';
import { router } from 'expo-router';
import { useState } from 'react';
import { Alert } from 'react-native';

import { GradeCard } from '@/components/grade-card';
import { LanguageSwitch } from '@/components/language-switch';
import { customer, useCustomer } from '@/lib/customer';
import { errorText } from '@/lib/errors';
import { AftersaleApi } from '@/services/aftersale.service';

/** My page: guest → login (PKCE); logged in but not a member → join; member → info + logout. */
export default function Account() {
  const t = useT();
  const lang = useLanguage();
  const theme = useTheme();
  const c = useCustomer();
  const [error, setError] = useState('');
  // Expo Go cannot receive homeplus-express://callback (the only redirect the realm allows)
  const inExpoGo = Constants.executionEnvironment === ExecutionEnvironment.StoreClient;

  /** C-20 leave the shop after a confirmation; the login account stays, so the session ends as "needs join". */
  function leave() {
    return new Promise<void>((resolve) =>
      Alert.alert(t('acc.leave'), t('acc.leaveConfirm'), [
        { text: t('common.cancel'), style: 'cancel', onPress: () => resolve() },
        {
          text: t('common.confirm'),
          style: 'destructive',
          onPress: () =>
            void AftersaleApi.leave()
              .then(() => customer.restore())
              .catch((e) => setError(errorText(e, t)))
              .finally(resolve),
        },
      ]),
    );
  }

  async function login() {
    setError('');
    try {
      const ok = await customer.login();
      if (ok && customer.get().status === 'needsJoin') router.push('/join');
    } catch (e) {
      setError(errorText(e, t));
    }
  }

  return (
    <Screen scroll testID="account-screen">
      {c.status === 'member' && <GradeCard />}
      {c.status === 'member' ? (
        <Card testID="account-member">
          <AppText variant="subtitle">{t('shop.title')}</AppText>
          {!!c.member.joinedAt && (
            <AppText muted>{t('shop.account.member', { date: new Date(c.member.joinedAt).toLocaleDateString(lang) })}</AppText>
          )}
          <Button testID="account-orders" title={t('ord.title')} onPress={() => router.push('/orders')} />
          <Button testID="account-reviews" variant="secondary" title={t('rv.mine')} onPress={() => router.push('/reviews')} />
          <Button testID="account-inquiries" variant="secondary" title={t('iq.mine')} onPress={() => router.push('/inquiries')} />
          <Button testID="account-addresses" variant="secondary" title={t('addr.title')} onPress={() => router.push('/addresses')} />
          <Button testID="account-mileage" variant="secondary" title={t('mil.title')} onPress={() => router.push('/mileage')} />
          <Button testID="account-logout" variant="secondary" title={t('shop.account.logout')} onPress={() => customer.logout()} />
          <Button testID="account-leave" variant="ghost" title={t('acc.leave')} onPress={leave} />
        </Card>
      ) : c.status === 'needsJoin' ? (
        <Card testID="account-needs-join">
          <AppText>{t('shop.join.title')}</AppText>
          <Button testID="account-join" title={t('shop.join.submit')} onPress={() => router.push('/join')} />
          <Button testID="account-logout" variant="ghost" title={t('shop.account.logout')} onPress={() => customer.logout()} />
        </Card>
      ) : (
        <Card testID="account-guest">
          <AppText>{t('shop.account.guest')}</AppText>
          <Button testID="account-login" title={t('shop.account.login')} onPress={login} />
          {inExpoGo && (
            <AppText variant="caption" muted testID="account-devbuild">
              {t('shop.account.devBuild')}
            </AppText>
          )}
        </Card>
      )}
      {!!error && (
        <AppText testID="account-error" color={theme.colors.danger}>
          {error}
        </AppText>
      )}
      <Button testID="account-help" variant="secondary" title={t('help.title')} onPress={() => router.push('/help')} />
      <LanguageSwitch />
    </Screen>
  );
}
