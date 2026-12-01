import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen } from '@terp/ui';
import { router } from 'expo-router';

import { session, useSession } from '@/lib/session';

/** Me (S-02 entry points + S-18 settings + logout). The PoC screens stay reachable in development builds only. */
export default function Me() {
  const t = useT();
  const s = useSession();
  const me = s.status === 'signedIn' ? s.me : null;
  return (
    <Screen scroll testID="me-screen">
      <Card>
        <AppText variant="subtitle" testID="me-username">
          {me?.username ?? '-'}
        </AppText>
        <AppText muted>{t('home.roles', { roles: me?.roles?.join(', ') || '-' })}</AppText>
      </Card>
      <Button testID="me-edit" variant="secondary" title={t('me.edit')} onPress={() => router.push('/profile/edit')} />
      <Button testID="me-password" variant="secondary" title={t('me.password')} onPress={() => router.push('/profile/password')} />
      <Button testID="me-settings" variant="secondary" title={t('me.settings')} onPress={() => router.push('/settings')} />
      {__DEV__ && (
        <>
          <AppText variant="label">{t('me.devTools')}</AppText>
          <Button testID="me-scan" variant="ghost" title={t('home.scan')} onPress={() => router.push('/scan')} />
          <Button testID="me-pay" variant="ghost" title={t('home.pay')} onPress={() => router.push('/pay')} />
        </>
      )}
      <Button testID="me-logout" variant="danger" title={t('menu.logout')} onPress={() => session.signOut()} />
    </Screen>
  );
}
