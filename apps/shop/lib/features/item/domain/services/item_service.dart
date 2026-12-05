import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/domain/repositories/item_repository_interface.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';

class ItemService implements ItemServiceInterface {
  final ItemRepositoryInterface itemRepository;
  ItemService({required this.itemRepository});

  @override
  Future<ApiResult<IPage<ItemModel>>> getCategoryItems(
    String storeId,
    String categoryId,
    int page,
  ) => itemRepository.getItems(storeId, categoryId: categoryId, page: page);

  @override
  Future<ApiResult<IPage<ItemModel>>> getCollectionItems(
    String storeId,
    String shopCategoryId,
  ) async {
    final result = await itemRepository.getShopCategoryItems(
      storeId,
      shopCategoryId,
    );
    final items = result.data ?? const <ItemModel>[];
    return ApiResult(
      statusCode: result.statusCode,
      result: result.result,
      code: result.code,
      message: result.message,
      errors: result.errors,
      data: IPage(
        content: items,
        size: items.length,
        totalElements: items.length,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<ApiResult<ItemDetailModel>> getItem(String storeId, String itemId) =>
      itemRepository.getItem(storeId, itemId);

  @override
  Future<ApiResult<List<ShopCategoryModel>>> getMenuCategories() =>
      itemRepository.getShopCategories('MENU');

  @override
  List<RecentItemModel> getRecentItems() => itemRepository.getRecentItems();

  @override
  Future<List<RecentItemModel>> addRecentItem(RecentItemModel item) async {
    final next = RecentItemModel.push(itemRepository.getRecentItems(), item);
    await itemRepository.saveRecentItems(next);
    return next;
  }

  @override
  Future<void> clearRecentItems() => itemRepository.saveRecentItems(const []);
}
