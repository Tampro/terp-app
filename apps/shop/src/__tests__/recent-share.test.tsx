import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { Share } from 'react-native';

import Search from '@/app/(tabs)/search';
import { pushRecent, recent, RECENT_MAX } from '@/lib/recent';
import { itemShareMessage, shareItem } from '@/lib/share';
import { storeSelect } from '@/lib/store-select';
import { ShopApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(() => Promise.resolve()), deleteItemAsync: jest.fn(() => Promise.resolve()) }));
jest.mock('expo-router', () => ({ router: { push: jest.fn() }, Stack: { Screen: () => null }, useLocalSearchParams: () => ({}) }));
const { router } = jest.requireMock('expo-router');
const SecureStore = jest.requireMock('expo-secure-store');

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  recent.reset();
  storeSelect.reset({ id: '7', name: 'ZZ Store', source: 'location' });
});

describe('recently viewed', () => {
  it('newest first, no duplicates, at most RECENT_MAX, names cut', () => {
    let list = pushRecent([], { id: 'a', name: 'A' });
    list = pushRecent(list, { id: 'b', name: 'B' });
    list = pushRecent(list, { id: 'a', name: 'A' });
    expect(list.map((x) => x.id)).toEqual(['a', 'b']);
    for (let i = 0; i < 20; i++) list = pushRecent(list, { id: `i${i}`, name: 'x'.repeat(100) });
    expect(list).toHaveLength(RECENT_MAX);
    expect(list[0]).toEqual({ id: 'i19', name: 'x'.repeat(40) });
  });

  it('restores from the device and ignores broken data', async () => {
    SecureStore.getItemAsync.mockResolvedValueOnce(JSON.stringify([{ id: '1', name: 'ZZ Milk' }, { bad: true }]));
    await recent.init();
    expect(recent.get()).toEqual([{ id: '1', name: 'ZZ Milk' }]);
    SecureStore.getItemAsync.mockResolvedValueOnce('{not json');
    await recent.init();
    expect(recent.get()).toEqual([]);
  });

  it('search tab lists them, opens one, clears them', async () => {
    jest.spyOn(ShopApi, 'popularKeywords').mockResolvedValue({ keywords: [] });
    recent.add({ id: '11', name: 'ZZ Milk' });
    await waitFor(() => expect(SecureStore.setItemAsync).toHaveBeenCalledWith('erp.shop.recent', JSON.stringify([{ id: '11', name: 'ZZ Milk' }])));
    await render(<Search />);
    await fireEvent.press(await screen.findByTestId('recent-11'));
    expect(router.push).toHaveBeenCalledWith({ pathname: '/item/[id]', params: { id: '11' } });
    await fireEvent.press(screen.getByTestId('recent-clear'));
    expect(screen.queryByTestId('recent')).toBeNull();
    await waitFor(() => expect(SecureStore.deleteItemAsync).toHaveBeenCalledWith('erp.shop.recent'));
  });
});

describe('share', () => {
  it('message = name, price · store, app link', async () => {
    expect(itemShareMessage({ itemId: '11', name: 'ZZ Milk', salePrice: 12000 }, 'ZZ Store')).toBe(
      'ZZ Milk\n₩12,000 · ZZ Store\nhomeplus-express://item/11',
    );
    const share = jest.spyOn(Share, 'share').mockRejectedValue(new Error('dismissed'));
    await expect(shareItem({ itemId: '11', name: 'ZZ Milk' })).resolves.toBeUndefined();
    expect(share).toHaveBeenCalled();
  });
});
