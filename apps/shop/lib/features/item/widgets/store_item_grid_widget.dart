import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/widgets/item_card_widget.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/paginator.dart';
import 'package:homeplus_express/util/material.dart';

/// Item grid of the selected store; reloads when the store changes, asks for a store when there is none.
class StoreItemGridWidget extends StatefulWidget {
  final PageFetcher<ItemModel> Function(String storeId) fetcherFor;
  const StoreItemGridWidget({super.key, required this.fetcherFor});

  @override
  State<StoreItemGridWidget> createState() => _StoreItemGridWidgetState();
}

class _StoreItemGridWidgetState extends State<StoreItemGridWidget> {
  final StoreController _store = Get.find();
  late final Paginator<ItemModel> _paginator = Paginator(
    (_) async => throw StateError('no store'),
  );
  late void Function() _removeListener;
  String? _storeId;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _removeListener = _store.addListener(_onStore);
    _onStore();
  }

  void _onStore() {
    final id = _store.storeId;
    if (_started && id == _storeId) return;
    _started = true;
    _storeId = id;
    if (id == null) {
      _paginator.clear();
    } else {
      _paginator.reset(widget.fetcherFor(id));
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _removeListener();
    _paginator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_storeId == null) return const ChooseStoreWidget();
    return PaginatedListWidget<ItemModel>(
      paginator: _paginator,
      headers: const [SliverToBoxAdapter(child: StoreBarWidget())],
      itemBuilder: (_, item) => ItemCardWidget(item: item),
    );
  }
}
