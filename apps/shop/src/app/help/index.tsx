import { useT, type TranslationKey } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, TextField, useTheme } from '@terp/ui';
import { router, Stack } from 'expo-router';
import { useState } from 'react';
import { FlatList, Linking, Pressable, View } from 'react-native';

import { errorText } from '@/lib/errors';
import { htmlToText } from '@/lib/html';
import { useLoad } from '@/lib/use-load';
import { usePaged } from '@/lib/use-paged';
import { ShopApi } from '@/services/shop.service';
import { openDays, SupportApi, telUrl, type Faq, type Portal } from '@/services/support.service';

/**
 * C-19 customer centre: contact and opening hours, "ask us" (1:1 question, C-13), FAQ with search, legal / info pages.
 * Everything comes from the company's public support portal; without one (supportSlug null) only the 1:1 question is left.
 */
export default function Help() {
  const t = useT();
  const home = useLoad(() => ShopApi.home());
  const slug = home.data?.supportSlug ?? null;

  if (home.loading) return <Loading />;
  if (home.error) return <ErrorView message={errorText(home.error, t)} onRetry={home.reload} retryLabel={t('state.retry')} testID="help-error" />;
  return (
    <>
      <Stack.Screen options={{ title: t('help.title') }} />
      {slug ? <PortalHelp slug={slug} /> : <NoPortal />}
    </>
  );
}

function AskButton() {
  const t = useT();
  return <Button testID="help-ask" title={t('iq.askOneToOne')} onPress={() => router.push('/inquiries')} />;
}

function NoPortal() {
  const t = useT();
  return (
    <View style={{ padding: 16, gap: 12 }} testID="help-no-portal">
      <EmptyView title={t('help.noPortal')} />
      <AskButton />
    </View>
  );
}

function PortalHelp({ slug }: { slug: string }) {
  const t = useT();
  const theme = useTheme();
  const portal = useLoad(() => SupportApi.portal(slug), [slug]);
  const [text, setText] = useState('');
  const [keyword, setKeyword] = useState('');
  const faqs = usePaged((p) => SupportApi.faqs(slug, keyword, p), [slug, keyword]);
  const [open, setOpen] = useState<string>();

  const header = (
    <View style={{ gap: 12, marginBottom: 4 }}>
      {portal.data && <ContactCard portal={portal.data} />}
      <AskButton />
      <AppText variant="subtitle">{t('help.faq')}</AppText>
      <TextField
        testID="help-search"
        placeholder={t('help.searchFaq')}
        value={text}
        onChangeText={setText}
        returnKeyType="search"
        onSubmitEditing={() => setKeyword(text.trim().slice(0, 100))}
        maxLength={100}
      />
    </View>
  );

  const pages = portal.data?.pages ?? [];
  const footer = (
    <View style={{ gap: 8, marginTop: 8 }}>
      {faqs.hasMore && <Button testID="help-faq-more" variant="ghost" title={t('inbox.loadMore')} onPress={faqs.more} />}
      {pages.length > 0 && <AppText variant="label">{t('help.pages')}</AppText>}
      {pages.map((p) => (
        <Button
          key={p.id}
          testID={`help-page-${p.slug}`}
          variant="secondary"
          title={p.title ?? '-'}
          onPress={() => {
            if (p.slug) router.push({ pathname: '/help/[page]', params: { page: p.slug, slug, title: p.title ?? '' } });
          }}
        />
      ))}
    </View>
  );

  if (faqs.loading && !faqs.items.length) return <Loading />;
  return (
    <FlatList
      testID="help"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 8 }}
      data={faqs.items}
      keyExtractor={(f, i) => f.id ?? `f${i}`}
      ListHeaderComponent={header}
      ListFooterComponent={footer}
      ListEmptyComponent={
        faqs.error ? (
          <AppText testID="help-faq-error" color={theme.colors.danger}>
            {errorText(faqs.error, t)}
          </AppText>
        ) : (
          <AppText muted testID="help-faq-empty">
            {t('help.noFaq')}
          </AppText>
        )
      }
      renderItem={({ item }) => <FaqRow f={item} open={open === item.id} onToggle={() => setOpen(open === item.id ? undefined : item.id)} />}
    />
  );
}

function FaqRow({ f, open, onToggle }: { f: Faq; open: boolean; onToggle: () => void }) {
  const theme = useTheme();
  return (
    <Pressable
      testID={`faq-${f.id}`}
      accessibilityRole="button"
      accessibilityState={{ expanded: open }}
      onPress={onToggle}
      style={{ padding: 12, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface, gap: 6 }}>
      <AppText variant="label">Q. {f.title ?? ''}</AppText>
      {open && (
        <AppText testID={`faq-${f.id}-answer`} selectable>
          {htmlToText(f.description)}
        </AppText>
      )}
    </Pressable>
  );
}

function ContactCard({ portal }: { portal: Portal }) {
  const t = useT();
  const s = portal.content?.supportInformation;
  const c = portal.content?.contactInformation;
  const phone = s?.phoneSupport || c?.phone;
  const tel = telUrl(phone);
  const days = openDays(s?.businessHours);
  const hours = [s?.openingHours, s?.closingHours].filter(Boolean).join(' – ');
  return (
    <Card testID="help-contact">
      {!!portal.brandName && <AppText variant="subtitle">{portal.brandName}</AppText>}
      {days.length > 0 && (
        <AppText testID="help-days">
          {days.map((d) => t(`day.${d}` as TranslationKey)).join(', ')}
          {hours ? ` · ${hours}` : ''}
        </AppText>
      )}
      {!!s?.responseTime && <AppText variant="caption" muted>{t('help.responseTime', { time: s.responseTime })}</AppText>}
      {!!tel && <Button testID="help-call" variant="secondary" title={t('help.call', { phone: String(phone) })} onPress={() => void Linking.openURL(tel)} />}
      {!!c?.email && (
        <Button testID="help-email" variant="ghost" title={c.email} onPress={() => void Linking.openURL(`mailto:${c.email}`)} />
      )}
      {!!c?.address && <AppText variant="caption" muted>{c.address}</AppText>}
    </Card>
  );
}
