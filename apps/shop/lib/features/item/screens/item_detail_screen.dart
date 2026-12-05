import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_image_widget.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/item/controllers/item_controller.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';
import 'package:homeplus_express/features/item/widgets/add_to_cart_widget.dart';
import 'package:homeplus_express/features/item/widgets/item_feedback_widget.dart';
import 'package:homeplus_express/features/mypage/widgets/restock_button_widget.dart';
import 'package:homeplus_express/features/mypage/widgets/wish_button_widget.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/html_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';
import 'package:share_plus/share_plus.dart';

/// C-07 item detail at the selected store. STO_017 = not sold at this store. Opening it records "recently viewed".
class ItemDetailScreen extends StatefulWidget {
  final String itemId;
  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  static const String _notHereCode = 'STO_017';

  final StoreController _store = Get.find();
  final ItemServiceInterface _service = Get.find();
  late void Function() _removeListener;
  String? _storeId;
  ApiResult<ItemDetailModel>? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _storeId = _store.storeId;
    _removeListener = _store.addListener(() {
      if (_store.storeId != _storeId) {
        _storeId = _store.storeId;
        _load();
      }
    });
    _load();
  }

  @override
  void dispose() {
    _removeListener();
    super.dispose();
  }

  Future<void> _load() async {
    final storeId = _storeId;
    if (storeId == null) {
      setState(() => _result = null);
      return;
    }
    setState(() => _loading = true);
    final result = await _service.getItem(storeId, widget.itemId);
    if (!mounted || storeId != _storeId) return;
    setState(() {
      _result = result;
      _loading = false;
    });
    final item = result.data?.item;
    if (result.isSuccess && item != null) {
      Get.find<ItemController>().addRecentItem(item);
    }
  }

  Future<void> _share(ItemModel item) async {
    final text = [
      item.name ?? '',
      [
        PriceConverterHelper.convertPrice(item.salePrice),
        _store.selectedStore?.name,
      ].whereType<String>().join(' · '),
      AppConstants.itemAppLink(item.itemId ?? widget.itemId),
    ].where((s) => s.isNotEmpty).join('\n');
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: item.name),
      );
    } catch (_) {
      // The sheet failed to open or was dismissed: nothing to tell the customer.
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeId = _storeId;
    final result = _result;
    final detail = result?.data;
    final Widget body;
    if (storeId == null) {
      body = const ChooseStoreWidget();
    } else if (_loading && detail == null) {
      body = const CustomLoaderWidget();
    } else if (result == null || !result.isSuccess) {
      body = result?.code == _notHereCode
          ? StateMessageWidget(message: 'item_not_here'.tr)
          : StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: result?.isNetworkError == true
                  ? 'common_offline'.tr
                  : (result?.message ?? 'common_error'.tr),
              onRetry: _load,
            );
    } else {
      body = _DetailBody(
        storeId: storeId,
        detail: detail ?? const ItemDetailModel(),
        onRefresh: _load,
      );
    }
    final item = detail?.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item?.name ?? ''),
        actions: [
          if (item != null && result?.isSuccess == true)
            WishButtonWidget(itemId: item.itemId ?? widget.itemId),
          if (item != null && result?.isSuccess == true)
            IconButton(
              tooltip: 'item_share'.tr,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _share(item),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _DetailBody extends StatelessWidget {
  final String storeId;
  final ItemDetailModel detail;
  final Future<void> Function() onRefresh;
  const _DetailBody({
    required this.storeId,
    required this.detail,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = detail.item;
    final width = MediaQuery.sizeOf(context).width;
    final images = detail.imageUrls.isNotEmpty
        ? detail.imageUrls
        : [?item.mainImageUrl];
    final description = HtmlHelper.toPlainText(detail.description);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        children: [
          const StoreBarWidget(),
          SizedBox(
            height: width,
            child: images.isEmpty
                ? CustomImageWidget(image: null, width: width, height: width)
                : PageView.builder(
                    itemCount: images.length,
                    itemBuilder: (_, i) => CustomImageWidget(
                      image: images[i],
                      width: width,
                      height: width,
                      semanticLabel: item.name,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.name ?? '-',
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeExtraLarge,
                  ),
                ),
                if (detail.shortDescription?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: Dimensions.paddingSizeExtraSmall,
                    ),
                    child: Text(
                      detail.shortDescription!,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(
                  PriceConverterHelper.convertPrice(item.salePrice),
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeOverLarge,
                  ),
                ),
                if (item.is19Plus)
                  Text(
                    '${'item_19_badge'.tr} · ${'item_19_required'.tr}',
                    style: TextStyle(color: scheme.error),
                  ),
                if (item.soldOut)
                  Text(
                    'item_sold_out'.tr,
                    style: TextStyle(color: scheme.error),
                  )
                else if (item.purchaseLimitQty != null)
                  Text(
                    'item_limit'.trParams({'n': '${item.purchaseLimitQty}'}),
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                AddToCartWidget(storeId: storeId, item: item),
                if (item.soldOut && item.itemId != null) ...[
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  RestockButtonWidget(storeId: storeId, itemId: item.itemId!),
                ],
                if (description.isNotEmpty) ...[
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  Text('item_description'.tr, style: robotoBold),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  SelectableText(description),
                ],
              ],
            ),
          ),
          if (item.itemId != null)
            ItemFeedbackWidget(
              itemId: item.itemId!,
              storeId: storeId,
              itemName: item.name,
            ),
        ],
      ),
    );
  }
}
