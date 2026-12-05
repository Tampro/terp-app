import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/mypage_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/widgets/shelf_item_tile_widget.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// P9 frequently bought (자주 구매한 상품): paid orders of the last 12 months, most orders first, with the price and
/// stock at the selected store and add to cart.
class FrequentItemsScreen extends StatefulWidget {
  const FrequentItemsScreen({super.key});

  @override
  State<FrequentItemsScreen> createState() => _FrequentItemsScreenState();
}

class _FrequentItemsScreenState extends State<FrequentItemsScreen> {
  final MyPageController _controller = Get.find();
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
      _controller.frequent.refresh();
    });
    _controller.frequent.refresh();
  }

  @override
  void dispose() {
    _removeListener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('freq_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<FrequentItemModel>(
        paginator: _controller.frequent,
        grid: false,
        emptyMessage: 'freq_empty'.tr,
        headers: const [SliverToBoxAdapter(child: StoreBarWidget())],
        itemBuilder: (context, f) {
          final itemId = f.itemId;
          final storeId = _store.storeId;
          if (itemId == null || storeId == null) return const SizedBox.shrink();
          return ShelfItemTileWidget(
            storeId: storeId,
            itemId: itemId,
            fallbackName: f.name,
            shelf: f.shelf,
            details: [
              'freq_times'.trParams({
                'times': '${f.times}',
                'qty': '${f.quantity}',
              }),
              'freq_last'.trParams({
                'date': DateConverterHelper.dateToDisplay(f.lastBoughtAt),
              }),
            ],
          );
        },
      ),
    ),
  );
}
