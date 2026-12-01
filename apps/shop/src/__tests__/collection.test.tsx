import { ApiError } from '@terp/core';
import { languageStore } from '@terp/i18n';
import { fireEvent, render, screen } from '@testing-library/react-native';

import Home from '@/app/(tabs)/index';
import Collection from '@/app/collection/[id]';
import { storeSelect } from '@/lib/store-select';
import { ShopApi } from '@/services/shop.service';

jest.mock('expo-secure-store', () => ({ getItemAsync: jest.fn(), setItemAsync: jest.fn(), deleteItemAsync: jest.fn() }));
let mockParams: Record<string, string> = {};
jest.mock('expo-router', () => ({ router: { push: jest.fn() }, Stack: { Screen: () => null }, useLocalSearchParams: () => mockParams }));
const { router } = jest.requireMock('expo-router');

beforeEach(() => {
  jest.restoreAllMocks();
  jest.clearAllMocks();
  languageStore.reset('vi');
  storeSelect.reset({ id: '7', name: 'ZZ Store', source: 'location' });
  mockParams = { id: '5', name: 'ZZ Best' };
});

describe('Home sub-pages', () => {
  it('MENU categories as chips and "see all" on a theme open the collection', async () => {
    jest.spyOn(ShopApi, 'home').mockResolvedValue({ themes: { THEME_TOP: [{ id: '9', name: 'ZZ Hàng mới', items: [{ itemId: '1', name: 'ZZ Milk' }] }] } });
    const cats = jest.spyOn(ShopApi, 'shopCategories').mockResolvedValue([{ id: '5', name: 'ZZ Best', placement: 'MENU' }]);
    await render(<Home />);
    await fireEvent.press(await screen.findByTestId('menu-5'));
    expect(cats).toHaveBeenCalledWith('MENU');
    expect(router.push).toHaveBeenCalledWith({ pathname: '/collection/[id]', params: { id: '5', name: 'ZZ Best' } });
    await fireEvent.press(screen.getByTestId('theme-9-all'));
    expect(router.push).toHaveBeenLastCalledWith({ pathname: '/collection/[id]', params: { id: '9', name: 'ZZ Hàng mới' } });
  });

  it('menu failure only hides the row', async () => {
    jest.spyOn(ShopApi, 'home').mockResolvedValue({});
    jest.spyOn(ShopApi, 'shopCategories').mockRejectedValue(new ApiError(503, 'STO_006', 'down'));
    await render(<Home />);
    expect(await screen.findByTestId('shop-home')).toBeOnTheScreen();
    expect(screen.queryByTestId('home-menu')).toBeNull();
  });
});

describe('Collection', () => {
  it('items of the shop category at the selected store', async () => {
    const items = jest.spyOn(ShopApi, 'shopCategoryItems').mockResolvedValue([{ itemId: '1', name: 'ZZ Milk', salePrice: 12000 }]);
    await render(<Collection />);
    expect(await screen.findByText('ZZ Milk')).toBeOnTheScreen();
    expect(items).toHaveBeenCalledWith('7', '5');
  });

  it('switched-off category (STO_026) → error with retry', async () => {
    jest.spyOn(ShopApi, 'shopCategoryItems').mockRejectedValue(new ApiError(404, 'STO_026', 'Danh mục không còn hoạt động.'));
    await render(<Collection />);
    expect(await screen.findByTestId('collection-items-error')).toHaveTextContent(/Danh mục không còn hoạt động\./);
  });
});
