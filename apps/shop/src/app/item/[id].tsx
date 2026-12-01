import { useT } from '@terp/i18n';
import { AppText, Button, Card, EmptyView, ErrorView, Loading, Screen, useTheme } from '@terp/ui';
import { Image } from 'expo-image';
import { Stack, useLocalSearchParams } from 'expo-router';
import { useEffect } from 'react';
import { ScrollView, useWindowDimensions } from 'react-native';

import { AddToCart } from '@/components/add-to-cart';
import { ItemFeedback } from '@/components/item-feedback';
import { StoreBar } from '@/components/store-bar';
import { errorText } from '@/lib/errors';
import { htmlToText } from '@/lib/html';
import { formatWon } from '@/lib/money';
import { recent } from '@/lib/recent';
import { shareItem } from '@/lib/share';
import { useSelectedStore } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { ShopApi } from '@/services/shop.service';

/** C-07 item detail at the selected store (+ add to cart, C-08). STO_017 = not sold at this store. */
export default function ItemDetail() {
  const t = useT();
  const theme = useTheme();
  const { width } = useWindowDimensions();
  const { id } = useLocalSearchParams<{ id?: string }>();
  const store = useSelectedStore();
  const detail = useLoad(() => (store && id ? ShopApi.item(store.id, String(id)) : Promise.resolve(null)), [store?.id, id]);
  const seenId = detail.data?.item?.itemId;
  const seenName = detail.data?.item?.name;
  // C-22: remember what was opened (device only)
  useEffect(() => {
    if (seenId && seenName) recent.add({ id: String(seenId), name: seenName });
  }, [seenId, seenName]);

  if (!store)
    return (
      <Screen>
        <StoreBar />
      </Screen>
    );
  if (detail.loading) return <Loading />;
  if (detail.error)
    return detail.error.code === 'STO_017' ? (
      <EmptyView title={t('shop.item.notHere')} testID="item-not-here" />
    ) : (
      <ErrorView message={errorText(detail.error, t)} onRetry={detail.reload} retryLabel={t('state.retry')} />
    );

  const d = detail.data;
  const it = d?.item ?? {};
  const images = d?.imageUrls ?? [];
  const desc = htmlToText(d?.description);
  return (
    <Screen scroll padded={false} testID="item-detail">
      <Stack.Screen options={{ title: it.name ?? '' }} />
      {images.length > 0 && (
        <ScrollView horizontal pagingEnabled showsHorizontalScrollIndicator={false}>
          {images.map((u, i) => (
            <Image key={`${i}-${u}`} source={{ uri: u }} style={{ width, height: width, backgroundColor: theme.colors.surfaceMuted }} contentFit="cover" />
          ))}
        </ScrollView>
      )}
      <Card style={{ margin: 16 }}>
        <AppText variant="title">{it.name ?? '-'}</AppText>
        {!!d?.shortDescription && <AppText muted>{d.shortDescription}</AppText>}
        <AppText variant="subtitle" testID="item-price">
          {formatWon(it.salePrice)}
        </AppText>
        {it.is19Plus && (
          <AppText color={theme.colors.danger} testID="item-19">
            {t('age.badge')} · {t('age.required')}
          </AppText>
        )}
        {it.soldOut ? (
          <AppText color={theme.colors.danger} testID="item-sold-out">
            {t('shop.soldOut')}
          </AppText>
        ) : it.purchaseLimitQty ? (
          <AppText variant="caption" muted>
            {t('shop.limit', { n: it.purchaseLimitQty })}
          </AppText>
        ) : null}
        <AddToCart storeId={store.id} item={it} />
        <Button testID="item-share" variant="ghost" title={t('shop.share')} onPress={() => shareItem(it, store.name)} />
      </Card>
      {!!desc && (
        <Card style={{ marginHorizontal: 16, marginBottom: 16 }}>
          <AppText variant="label">{t('shop.item.description')}</AppText>
          <AppText selectable>{desc}</AppText>
        </Card>
      )}
      {!!it.itemId && <ItemFeedback storeId={store.id} itemId={String(it.itemId)} itemName={it.name} />}
    </Screen>
  );
}
