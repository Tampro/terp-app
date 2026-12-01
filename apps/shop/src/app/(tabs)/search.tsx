import { useT } from '@terp/i18n';
import { AppText, Button, TextField, useTheme } from '@terp/ui';
import { router } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';

import { ItemGrid, withIds } from '@/components/item-grid';
import { StoreBar } from '@/components/store-bar';
import { recent, useRecent } from '@/lib/recent';
import { useSelectedStore } from '@/lib/store-select';
import { useLoad } from '@/lib/use-load';
import { usePaged } from '@/lib/use-paged';
import { ShopApi } from '@/services/shop.service';

/**
 * C-06 search at the selected store. Runs on submit (not on every key: the backend corrects typos / synonyms and
 * reports the query it used). Popular keywords are shown while nothing is searched.
 */
export default function Search() {
  const t = useT();
  const theme = useTheme();
  const store = useSelectedStore();
  const [text, setText] = useState('');
  const [query, setQuery] = useState('');
  const [effective, setEffective] = useState<string>();
  const popular = useLoad(() => ShopApi.popularKeywords());
  const seen = useRecent();
  const results = usePaged(
    async (page) => {
      if (!store || !query) return { content: [], last: true };
      const res = await ShopApi.search(store.id, query, page);
      setEffective(res?.effectiveQuery && res.effectiveQuery !== query ? res.effectiveQuery : undefined);
      return { ...(res?.items ?? {}), content: withIds(res?.items?.content) };
    },
    [store?.id, query],
  );

  const run = (q: string) => {
    const v = q.trim().slice(0, 100);
    setText(v);
    setQuery(v);
  };

  const header = (
    <View style={{ gap: 12 }}>
      <StoreBar />
      <TextField
        testID="search-input"
        placeholder={t('shop.search.placeholder')}
        value={text}
        onChangeText={setText}
        returnKeyType="search"
        onSubmitEditing={() => run(text)}
        maxLength={100}
      />
      {!query && (popular.data?.keywords?.length ?? 0) > 0 && (
        <View style={{ gap: 8 }}>
          <AppText variant="label">{t('shop.search.popular')}</AppText>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
            {(popular.data?.keywords ?? []).slice(0, 10).map((k) => (
              <Button key={`${k.rank}-${k.keyword}`} testID={`popular-${k.rank}`} variant="secondary" title={k.keyword ?? ''} onPress={() => run(k.keyword ?? '')} />
            ))}
          </View>
        </View>
      )}
      {!query && seen.length > 0 && (
        <View style={{ gap: 8 }} testID="recent">
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
            <AppText variant="label">{t('shop.recent')}</AppText>
            <Button testID="recent-clear" variant="ghost" title={t('shop.recentClear')} onPress={() => recent.clear()} />
          </View>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 8 }}>
            {seen.map((r) => (
              <Button
                key={r.id}
                testID={`recent-${r.id}`}
                variant="secondary"
                title={r.name}
                onPress={() => router.push({ pathname: '/item/[id]', params: { id: r.id } })}
              />
            ))}
          </View>
        </View>
      )}
      {!!effective && (
        <AppText variant="caption" color={theme.colors.textMuted} testID="search-corrected">
          {t('shop.search.corrected', { q: effective })}
        </AppText>
      )}
    </View>
  );

  return <ItemGrid testID="search-results" list={results} header={header} />;
}
