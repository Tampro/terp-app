import { useT } from '@terp/i18n';
import { AppText, useTheme } from '@terp/ui';
import { Image } from 'expo-image';
import { router } from 'expo-router';
import { Pressable, View } from 'react-native';

import { formatWon } from '@/lib/money';
import type { ItemRow } from '@/services/shop.service';

/** One item in a grid / list: image (signed URL, may be null), name, this store's price, sold-out / limit badges. */
export function ItemCard({ item, width }: { item: ItemRow; width?: number }) {
  const t = useT();
  const theme = useTheme();
  return (
    <Pressable
      testID={`item-${item.itemId}`}
      accessibilityRole="button"
      onPress={() => item.itemId && router.push({ pathname: '/item/[id]', params: { id: item.itemId } })}
      style={{ width, gap: 4, opacity: item.soldOut ? 0.55 : 1 }}>
      <View style={{ aspectRatio: 1, borderRadius: theme.radius.md, overflow: 'hidden', backgroundColor: theme.colors.surfaceMuted }}>
        {!!item.mainImageUrl && (
          <Image source={{ uri: item.mainImageUrl }} style={{ width: '100%', height: '100%' }} contentFit="cover" accessibilityIgnoresInvertColors />
        )}
      </View>
      <AppText variant="caption" numberOfLines={2}>
        {item.name ?? '-'}
      </AppText>
      <AppText variant="label" testID={`item-${item.itemId}-price`}>
        {formatWon(item.salePrice)}
      </AppText>
      {item.is19Plus && (
        <AppText variant="caption" color={theme.colors.danger} testID={`item-${item.itemId}-19`}>
          {t('age.badge')}
        </AppText>
      )}
      {item.soldOut ? (
        <AppText variant="caption" color={theme.colors.danger}>
          {t('shop.soldOut')}
        </AppText>
      ) : item.purchaseLimitQty ? (
        <AppText variant="caption" muted>
          {t('shop.limit', { n: item.purchaseLimitQty })}
        </AppText>
      ) : null}
    </Pressable>
  );
}
