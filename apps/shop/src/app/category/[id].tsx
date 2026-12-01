import { Stack, useLocalSearchParams } from 'expo-router';

import { ItemGrid, withIds } from '@/components/item-grid';
import { StoreBar } from '@/components/store-bar';
import { useSelectedStore } from '@/lib/store-select';
import { usePaged } from '@/lib/use-paged';
import { ShopApi } from '@/services/shop.service';

/** C-07 items of one category at the selected store (price / sold out per store). */
export default function CategoryItems() {
  const { id, name } = useLocalSearchParams<{ id?: string; name?: string }>();
  const store = useSelectedStore();
  const list = usePaged(
    async (page) => {
      if (!store || !id) return { content: [], last: true };
      const res = await ShopApi.items(store.id, { categoryId: String(id), page });
      return { ...res, content: withIds(res?.content) };
    },
    [store?.id, id],
  );
  return (
    <>
      <Stack.Screen options={{ title: typeof name === 'string' ? name : '' }} />
      <ItemGrid testID="category-items" list={list} header={<StoreBar />} />
    </>
  );
}
