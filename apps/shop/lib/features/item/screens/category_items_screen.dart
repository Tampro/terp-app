import 'package:get/get.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';
import 'package:homeplus_express/features/item/widgets/store_item_grid_widget.dart';
import 'package:homeplus_express/util/material.dart';

/// C-07 items of one category at the selected store (`/stores/{storeId}/items?categoryId`), paged by 20.
class CategoryItemsScreen extends StatelessWidget {
  final String categoryId;
  final String? name;
  const CategoryItemsScreen({super.key, required this.categoryId, this.name});

  @override
  Widget build(BuildContext context) {
    final ItemServiceInterface service = Get.find();
    return Scaffold(
      appBar: AppBar(title: Text(name ?? '')),
      body: StoreItemGridWidget(
        fetcherFor: (storeId) =>
            (page) => service.getCategoryItems(storeId, categoryId, page),
      ),
    );
  }
}
