import { useT } from '@terp/i18n';
import { AppText, Button, ErrorView, Loading, useTheme } from '@terp/ui';
import { Image } from 'expo-image';
import { router } from 'expo-router';
import { Pressable, RefreshControl, ScrollView, useWindowDimensions, View } from 'react-native';

import { ItemCard } from '@/components/item-card';
import { StoreBar } from '@/components/store-bar';
import { errorText } from '@/lib/errors';
import { openHttps } from '@/lib/open-url';
import { useSelectedStore } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { ShopApi, type Banner } from '@/services/shop.service';

/** C-05 home: main / partner banners and theme rows (theme items need a store: null without one). */
export default function Home() {
  const t = useT();
  const theme = useTheme();
  const { width } = useWindowDimensions();
  const store = useSelectedStore();
  const home = useLoad(() => ShopApi.home(store?.id), [store?.id]);
  // C-22 sub-pages: MENU shop categories (a failure only hides the row)
  const menu = useLoad(() => ShopApi.shopCategories('MENU').catch(() => []));
  const openCollection = (id?: string, name?: string) => {
    if (id) router.push({ pathname: '/collection/[id]', params: { id, name: name ?? '' } });
  };

  function openBanner(b: Banner) {
    if (b.linkType === 'ITEM' && b.linkTarget) router.push({ pathname: '/item/[id]', params: { id: b.linkTarget } });
    else if (b.linkType === 'CATEGORY' && b.linkTarget) router.push({ pathname: '/category/[id]', params: { id: b.linkTarget } });
    else if (b.linkType === 'URL') void openHttps(b.linkTarget);
  }

  const banners = [...(home.data?.banners?.HOME_MAIN ?? []), ...(home.data?.banners?.HOME_PARTNER ?? [])];
  const themes = [...(home.data?.themes?.THEME_TOP ?? []), ...(home.data?.themes?.THEME_BOTTOM ?? [])];
  const cardWidth = Math.min(160, (width - 16 * 2 - 12 * 2) / 2.4);

  return (
    <ScrollView
      testID="shop-home"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 16 }}
      refreshControl={<RefreshControl refreshing={home.refreshing} onRefresh={home.reload} tintColor={theme.colors.primary} />}>
      <StoreBar />
      {home.loading ? (
        <Loading />
      ) : home.error ? (
        <ErrorView message={errorText(home.error, t)} onRetry={home.reload} retryLabel={t('state.retry')} testID="home-error" />
      ) : (
        <>
          {(menu.data?.length ?? 0) > 0 && (
            <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8 }} testID="home-menu">
              {(menu.data ?? []).map((m) => (
                <Button key={m.id} testID={`menu-${m.id}`} variant="secondary" title={m.name ?? ''} onPress={() => openCollection(m.id, m.name)} />
              ))}
            </ScrollView>
          )}
          {banners.length > 0 && (
            <ScrollView horizontal pagingEnabled showsHorizontalScrollIndicator={false} testID="home-banners">
              {banners.map((b, i) => (
                <Pressable key={b.id ?? String(i)} onPress={() => openBanner(b)} accessibilityRole="button" accessibilityLabel={b.title ?? undefined}>
                  <Image
                    source={b.imageUrl ? { uri: b.imageUrl } : undefined}
                    style={{ width: width - 32, height: (width - 32) / 2, borderRadius: theme.radius.lg, backgroundColor: theme.colors.surfaceMuted, marginRight: 8 }}
                    contentFit="cover"
                  />
                </Pressable>
              ))}
            </ScrollView>
          )}
          {themes.map((th, i) =>
            th.items && th.items.length > 0 ? (
              <View key={th.id ?? String(i)} style={{ gap: 8 }} testID={`theme-${th.id}`}>
                <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
                  <AppText variant="subtitle" style={{ flex: 1 }}>
                    {th.name ?? ''}
                  </AppText>
                  <Button testID={`theme-${th.id}-all`} variant="ghost" title={t('shop.seeAll')} onPress={() => openCollection(th.id, th.name)} />
                </View>
                <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 12 }}>
                  {th.items.map((it) => (
                    <ItemCard key={it.itemId} item={it} width={cardWidth} />
                  ))}
                </ScrollView>
              </View>
            ) : null,
          )}
        </>
      )}
    </ScrollView>
  );
}
