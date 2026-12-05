import 'dart:convert';

import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/domain/repositories/item_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ItemRepository implements ItemRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  ItemRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<ApiResult<IPage<ItemModel>>> getItems(
    String storeId, {
    String? categoryId,
    int page = 0,
  }) => apiClient.getData(
    AppConstants.storeItems(storeId),
    query: {
      'categoryId': categoryId,
      'page': page,
      'size': AppConstants.pageSize,
    },
    auth: false,
    parse: ItemModel.pageFromJson,
  );

  @override
  Future<ApiResult<ItemDetailModel>> getItem(String storeId, String itemId) =>
      apiClient.getData(
        AppConstants.storeItem(storeId, itemId),
        auth: false,
        parse: (d) => d is Map<String, dynamic>
            ? ItemDetailModel.fromJson(d)
            : const ItemDetailModel(),
      );

  @override
  Future<ApiResult<List<ShopCategoryModel>>> getShopCategories(
    String placement,
  ) => apiClient.getData(
    AppConstants.shopCategories,
    query: {'placement': placement},
    auth: false,
    parse: ShopCategoryModel.listFromJson,
  );

  @override
  Future<ApiResult<List<ItemModel>>> getShopCategoryItems(
    String storeId,
    String shopCategoryId,
  ) => apiClient.getData(
    AppConstants.shopCategoryItems(storeId, shopCategoryId),
    auth: false,
    parse: ItemModel.listFromJson,
  );

  @override
  List<RecentItemModel> getRecentItems() {
    final raw = sharedPreferences.getString(AppConstants.recentItemsKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw);
      return list is List
          ? list
                .map(RecentItemModel.fromJson)
                .whereType<RecentItemModel>()
                .toList()
          : const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveRecentItems(List<RecentItemModel> items) => items.isEmpty
      ? sharedPreferences.remove(AppConstants.recentItemsKey)
      : sharedPreferences.setString(
          AppConstants.recentItemsKey,
          jsonEncode(items.map((e) => e.toJson()).toList()),
        );
}
