import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/widgets/cart_line_widget.dart';
import 'package:homeplus_express/features/cart/widgets/cart_totals_widget.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/features/store/widgets/store_status_banner_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-08 cart tab: the member's cart at the selected store.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('tab_cart'.tr)),
    body: MemberGateWidget(builder: (_) => const _CartBody()),
  );
}

class _CartBody extends StatelessWidget {
  const _CartBody();

  @override
  Widget build(BuildContext context) => GetBuilder<StoreController>(
    builder: (store) {
      if (!store.hasStore) return const ChooseStoreWidget();
      return GetBuilder<CartController>(
        builder: (controller) {
          final cart = controller.cart;
          final Widget content;
          if (cart == null && controller.isLoading) {
            content = const CustomShimmerListWidget();
          } else if (cart == null && controller.error != null) {
            content = StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: controller.error!.isNetworkError
                  ? 'common_offline'.tr
                  : (controller.error!.message ?? 'common_error'.tr),
              onRetry: controller.getCart,
            );
          } else if (cart == null || cart.isEmpty) {
            content = StateMessageWidget(
              icon: Icons.shopping_cart_outlined,
              message: 'cart_empty'.tr,
            );
          } else {
            final scheme = Theme.of(context).colorScheme;
            content = ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              children: [
                for (final line in cart.lines)
                  CartLineWidget(
                    key: ValueKey(line.itemId),
                    line: line,
                    busy: controller.busyItems.contains(line.itemId),
                    blocked: controller.ordersBlocked,
                    onQuantity: (q) => controller.setQuantity(line, q),
                    onRemove: () => controller.remove(line),
                  ),
                Card(
                  child: SwitchListTile(
                    title: Text(
                      'cart_bag'.trParams({
                        'fee': PriceConverterHelper.convertPrice(cart.bagFee),
                      }),
                    ),
                    value: cart.bagRequested,
                    onChanged: controller.setBag,
                  ),
                ),
                CartTotalsWidget(data: TotalsData.ofCart(cart)),
                if (!cart.orderableNow && !cart.ordersBlocked)
                  Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Text(
                      'cart_closed'.trParams({
                        'time': DateConverterHelper.dateTimeToDisplay(
                          cart.opensAt,
                        ),
                      }),
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: CustomButtonWidget(
                    buttonText: 'cart_checkout'.tr,
                    onPressed: cart.canCheckout
                        ? () => Get.toNamed(RouteHelper.getCheckoutRoute())
                        : null,
                  ),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StoreBarWidget(showStatus: false),
              ..._blockedBanners(store, cart),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.getCart,
                  child: content,
                ),
              ),
            ],
          );
        },
      );
    },
  );

  /// The cart's own pause / maintenance first (fresher), else the shop status; the reason comes from the status.
  List<Widget> _blockedBanners(StoreController store, CartModel? cart) {
    final statusPause = store.pause;
    return [
      if (cart?.maintenance == true || store.underMaintenance)
        MaintenanceBannerWidget(
          message: cart?.maintenanceMessage ?? store.maintenance.message,
        ),
      if (cart?.paused == true)
        PauseBannerWidget(
          pause: PauseModel(
            paused: true,
            reason: statusPause?.reason,
            message: cart!.pauseMessage ?? statusPause?.message,
            resumeAt: cart.resumeAt ?? statusPause?.resumeAt,
          ),
        )
      else if (statusPause != null)
        PauseBannerWidget(pause: statusPause),
    ];
  }
}
