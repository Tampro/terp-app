import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';

abstract class ItemRepositoryInterface {
  Future<ApiResult<IPage<ItemModel>>> getItems(
    String storeId, {
    String? categoryId,
    int page = 0,
  });
  Future<ApiResult<ItemDetailModel>> getItem(String storeId, String itemId);
  Future<ApiResult<List<ShopCategoryModel>>> getShopCategories(
    String placement,
  );
  Future<ApiResult<List<ItemModel>>> getShopCategoryItems(
    String storeId,
    String shopCategoryId,
  );

  List<RecentItemModel> getRecentItems();
  Future<void> saveRecentItems(List<RecentItemModel> items);
}
