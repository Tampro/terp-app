import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';

abstract class ItemServiceInterface {
  Future<ApiResult<IPage<ItemModel>>> getCategoryItems(
    String storeId,
    String categoryId,
    int page,
  );

  /// The whole shop category as one last page (the backend does not page it).
  Future<ApiResult<IPage<ItemModel>>> getCollectionItems(
    String storeId,
    String shopCategoryId,
  );
  Future<ApiResult<ItemDetailModel>> getItem(String storeId, String itemId);
  Future<ApiResult<List<ShopCategoryModel>>> getMenuCategories();

  List<RecentItemModel> getRecentItems();
  Future<List<RecentItemModel>> addRecentItem(RecentItemModel item);
  Future<void> clearRecentItems();
}
