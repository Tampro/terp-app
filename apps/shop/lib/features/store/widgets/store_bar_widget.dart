import 'package:get/get.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_status_banner_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Which store prices come from, with "change"; without a store, the call to choose one. Below it, announced
/// maintenance and the store's pause ([showStatus] false where the screen shows its own, e.g. the cart).
class StoreBarWidget extends StatelessWidget {
  final bool showStatus;
  const StoreBarWidget({super.key, this.showStatus = true});

  @override
  Widget build(BuildContext context) => GetBuilder<StoreController>(
    builder: (controller) {
      final store = controller.selectedStore;
      if (store == null) return const ChooseStoreWidget(compact: true);
      final bar = _bar(context, controller);
      if (!showStatus) return bar;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [bar, const StoreStatusBannerWidget()],
      );
    },
  );

  Widget _bar(BuildContext context, StoreController controller) {
    final store = controller.selectedStore!;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        onTap: () => Get.toNamed(RouteHelper.getStoreRoute()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeExtraSmall,
          ),
          child: Row(
            children: [
              Icon(Icons.storefront_outlined, color: scheme.primary),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'store_current'.trParams({'name': store.displayName}),
                      style: robotoMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!store.orderableNow)
                      Text(
                        'store_closed'.trParams({
                          'time': store.opensAt == null
                              ? '-'
                              : DateConverterHelper.dateTimeToDisplay(
                                  store.opensAt,
                                ),
                        }),
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: scheme.error,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Get.toNamed(RouteHelper.getStoreRoute()),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    Dimensions.touchTarget,
                    Dimensions.touchTarget,
                  ),
                ),
                child: Text('store_change'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Choose a store" prompt for screens that need one (prices and stock are per store).
class ChooseStoreWidget extends StatelessWidget {
  final bool compact;
  const ChooseStoreWidget({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact) ...[
          Icon(
            Icons.storefront_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],
        Text('store_none'.tr, textAlign: TextAlign.center),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        FilledButton(
          onPressed: () => Get.toNamed(RouteHelper.getStoreRoute()),
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              Dimensions.touchTarget * 3,
              Dimensions.touchTarget,
            ),
          ),
          child: Text('store_choose'.tr),
        ),
      ],
    );
    if (compact) {
      return Card(
        margin: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: content,
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: content,
      ),
    );
  }
}
