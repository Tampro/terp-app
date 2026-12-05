import 'package:get/get.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';
import 'package:homeplus_express/features/item/widgets/store_item_grid_widget.dart';
import 'package:homeplus_express/util/material.dart';

/// C-22 sub-page (Best, new items, a home theme's "see all") = one storefront shop category at the selected store, in
/// the category's order. The backend returns the whole list at once. STO_026 = switched off meanwhile.
class CollectionScreen extends StatelessWidget {
  final String shopCategoryId;
  final String? name;
  const CollectionScreen({super.key, required this.shopCategoryId, this.name});

  @override
  Widget build(BuildContext context) {
    final ItemServiceInterface service = Get.find();
    return Scaffold(
      appBar: AppBar(title: Text(name ?? '')),
      body: StoreItemGridWidget(
        fetcherFor: (storeId) =>
            (_) => service.getCollectionItems(storeId, shopCategoryId),
      ),
    );
  }
}
