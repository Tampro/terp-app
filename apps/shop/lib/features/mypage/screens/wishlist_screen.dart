import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/wishlist_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/widgets/shelf_item_tile_widget.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// P9 wishlist (찜) at the selected store, newest first: price / sold-out / not on sale here, add to cart, remove.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final WishlistController _controller = Get.find();
  final StoreController _store = Get.find();
  late void Function() _removeListener;
  String? _storeId;

  @override
  void initState() {
    super.initState();
    _storeId = _store.storeId;
    _removeListener = _store.addListener(() {
      if (_store.storeId == _storeId) return;
      _storeId = _store.storeId;
      _controller.list.refresh();
    });
    _controller.list.refresh();
  }

  @override
  void dispose() {
    _removeListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('wish_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<WishModel>(
        paginator: _controller.list,
        grid: false,
        emptyMessage: 'wish_empty'.tr,
        headers: const [SliverToBoxAdapter(child: StoreBarWidget())],
        itemBuilder: (context, w) {
          final itemId = w.itemId;
          final storeId = _store.storeId;
          if (itemId == null || storeId == null) return const SizedBox.shrink();
          return ShelfItemTileWidget(
            storeId: storeId,
            itemId: itemId,
            // The shelf has no name when this store does not sell the item.
            fallbackName: 'wish_item_fallback'.trParams({'id': itemId}),
            shelf: w.shelf,
            details: [
              'wish_added_at'.trParams({
                'date': DateConverterHelper.dateToDisplay(w.addedAt),
              }),
            ],
            trailing: IconButton(
              tooltip: 'wish_remove'.tr,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _controller.remove(itemId),
            ),
          );
        },
      ),
    ),
  );
}
