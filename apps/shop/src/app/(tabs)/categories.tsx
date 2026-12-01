import { useT } from '@terp/i18n';
import { AppText, EmptyView, ErrorView, Loading, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { FlatList, Pressable, View } from 'react-native';

import { errorText } from '@/lib/errors';
import { useLoad } from '@/lib/use-load';
import { ShopApi } from '@/services/shop.service';

/** C-07 category list (public, ordered by name); a category opens its items for the selected store. */
export default function Categories() {
  const t = useT();
  const theme = useTheme();
  const cats = useLoad(() => ShopApi.categories());
  if (cats.loading) return <Loading />;
  if (cats.error) return <ErrorView message={errorText(cats.error, t)} onRetry={cats.reload} retryLabel={t('state.retry')} />;
  return (
    <FlatList
      testID="categories"
      style={{ backgroundColor: theme.colors.background }}
      contentContainerStyle={{ padding: 16, gap: 8, flexGrow: 1 }}
      data={cats.data ?? []}
      keyExtractor={(c, i) => c.id ?? `c${i}`}
      ListEmptyComponent={<EmptyView title={t('shop.noItems')} />}
      renderItem={({ item: c }) => (
        <Pressable
          testID={`category-${c.id}`}
          accessibilityRole="button"
          onPress={() => c.id && router.push({ pathname: '/category/[id]', params: { id: c.id, name: c.name ?? '' } })}
          style={{ flexDirection: 'row', alignItems: 'center', gap: 12, padding: 14, borderRadius: theme.radius.md, backgroundColor: theme.colors.surface }}>
          <View style={{ width: 12, height: 12, borderRadius: 6, backgroundColor: /^#[0-9a-f]{6}$/i.test(c.color ?? '') ? (c.color as string) : theme.colors.border }} />
          <AppText>{c.name ?? '-'}</AppText>
        </Pressable>
      )}
    />
  );
}
