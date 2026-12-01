import { Stack, useLocalSearchParams } from 'expo-router';

import { ItemGrid, withIds } from '@/components/item-grid';
import { StoreBar } from '@/components/store-bar';
import { useSelectedStore } from '@/lib/store-select';
import { usePaged } from '@/lib/use-paged';
import { ShopApi } from '@/services/shop.service';

/**
 * C-22 sub-page (Best, new items, …) = one storefront shop category (MENU or a home theme) at the selected store, in the
 * category's order. The backend returns the whole list (no paging, ≤ 200 items). STO_026 = switched off meanwhile.
 * TODO(assumption): dedicated sub-page APIs (plan r178–193) do not exist; Back Office curates them as shop categories.
 */
export default function Collection() {
  const { id, name } = useLocalSearchParams<{ id?: string; name?: string }>();
  const store = useSelectedStore();
  const list = usePaged(
    async () => {
      if (!store || !id) return { content: [], last: true };
      const rows = await ShopApi.shopCategoryItems(store.id, String(id));
      return { content: withIds(rows ?? []), last: true };
    },
    [store?.id, id],
  );
  return (
    <>
      <Stack.Screen options={{ title: typeof name === 'string' ? name : '' }} />
      <ItemGrid testID="collection-items" list={list} header={<StoreBar />} />
    </>
  );
}
