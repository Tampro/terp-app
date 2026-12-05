import 'package:get/get.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';

/// Catalog state shared across screens: storefront menu (MENU shop categories) and recently viewed items (C-22).
class ItemController extends GetxController {
  final ItemServiceInterface itemService;
  ItemController({required this.itemService})
    : recentItems = itemService.getRecentItems();

  List<RecentItemModel> recentItems;
  List<ShopCategoryModel> menuCategories = const [];

  @override
  void onInit() {
    super.onInit();
    getMenuCategories();
  }

  /// A failure only hides the menu row.
  Future<void> getMenuCategories() async {
    final result = await itemService.getMenuCategories();
    if (result.isSuccess) {
      menuCategories = result.data ?? const [];
      update();
    }
  }

  Future<void> addRecentItem(ItemModel item) async {
    final id = item.itemId;
    final name = item.name;
    if (id == null || name == null || name.isEmpty) return;
    if (recentItems.isNotEmpty && recentItems.first.id == id) return;
    recentItems = await itemService.addRecentItem(
      RecentItemModel(id: id, name: name),
    );
    update();
  }

  Future<void> clearRecentItems() async {
    recentItems = const [];
    update();
    await itemService.clearRecentItems();
  }
}
