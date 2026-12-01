import { useT } from '@terp/i18n';
import { AppText, Card, ErrorView, Loading, Screen } from '@terp/ui';
import { Stack, useLocalSearchParams } from 'expo-router';

import { errorText } from '@/lib/errors';
import { htmlToText } from '@/lib/html';
import { useLoad } from '@/lib/use-load';
import { SupportApi } from '@/services/support.service';

/** C-19 a portal page (terms, privacy, …): sanitized HTML shown as text. SUP_026 = page removed. */
export default function HelpPage() {
  const t = useT();
  const p = useLocalSearchParams<{ page?: string; slug?: string; title?: string }>();
  const page = useLoad(() => SupportApi.page(String(p.slug ?? ''), String(p.page ?? '')), [p.slug, p.page]);
  if (page.loading) return <Loading />;
  if (page.error) return <ErrorView message={errorText(page.error, t)} onRetry={page.reload} retryLabel={t('state.retry')} testID="help-page-error" />;
  return (
    <Screen scroll testID="help-page">
      <Stack.Screen options={{ title: page.data?.page?.title ?? (typeof p.title === 'string' ? p.title : '') }} />
      <Card>
        <AppText selectable>{htmlToText(page.data?.contents)}</AppText>
      </Card>
    </Screen>
  );
}
