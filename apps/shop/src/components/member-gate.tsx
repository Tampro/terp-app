import { useT } from '@terp/i18n';
import { AppText, Button, Card, Screen } from '@terp/ui';
import { router } from 'expo-router';
import type { ReactNode } from 'react';

import { useCustomer } from '@/lib/customer';

/** Cart, checkout and orders need a member: a guest is sent to My page (login), a non-member to the join screen. */
export function MemberGate({ children }: { children: ReactNode }) {
  const t = useT();
  const c = useCustomer();
  if (c.status === 'member') return <>{children}</>;
  const needsJoin = c.status === 'needsJoin';
  return (
    <Screen testID="member-gate">
      <Card>
        <AppText>{t(needsJoin ? 'shop.joinToShop' : 'shop.loginToShop')}</AppText>
        <Button
          testID="member-gate-go"
          title={t(needsJoin ? 'shop.join.submit' : 'shop.account.login')}
          onPress={() => router.push(needsJoin ? '/join' : '/account')}
        />
      </Card>
    </Screen>
  );
}
