import { useT } from '@terp/i18n';
import { Button, EmptyView, Screen } from '@terp/ui';
import { router, Stack } from 'expo-router';

/** Unknown deep link (terp-staff://… or a push route that no longer exists): say so, offer the way home. */
export default function NotFound() {
  const t = useT();
  return (
    <Screen testID="not-found">
      <Stack.Screen options={{ title: t('notFound.title') }} />
      <EmptyView title={t('notFound.title')} message={t('notFound.message')} />
      <Button testID="not-found-home" title={t('notFound.home')} onPress={() => router.replace('/')} />
    </Screen>
  );
}
