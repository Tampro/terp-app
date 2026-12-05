import 'package:get/get.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/checkout/controllers/checkout_controller.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Bottom sheet over the cart's `coupons` (my usable wallet coupons with their discount on this cart). Closes with
/// the chosen walletCouponId, '' for "no coupon", or null when dismissed.
class CouponPickerWidget extends StatelessWidget {
  final List<UsableCouponModel> coupons;
  final String? selectedId;

  const CouponPickerWidget({super.key, required this.coupons, this.selectedId});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          children: [
            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: Text(
                'co_coupon_choose'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
            ),
            ListTile(
              leading: Icon(
                selectedId == null
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text('co_coupon_none'.tr),
              onTap: () => Get.back(result: ''),
            ),
            if (coupons.isEmpty)
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Text(
                  'co_coupon_empty'.tr,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            for (final c in coupons)
              ListTile(
                enabled: c.applies,
                leading: Icon(
                  c.walletCouponId == selectedId
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(c.name ?? '-'),
                subtitle: Text(
                  c.applies
                      ? 'co_coupon_discount'.trParams({
                          'amount': PriceConverterHelper.convertPrice(
                            c.discount,
                          ),
                        })
                      : (CheckoutController.codeText(c.error) ?? ''),
                  style: TextStyle(
                    color: c.applies ? scheme.primary : scheme.error,
                  ),
                ),
                onTap: c.applies
                    ? () => Get.back(result: c.walletCouponId)
                    : null,
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: Text('co_coupon_get_more'.tr),
              onTap: () async {
                Get.back();
                await Get.toNamed(RouteHelper.getCouponClaimRoute());
                // New coupons show in the cart's list.
                await Get.find<CheckoutController>().preview();
              },
            ),
          ],
        ),
      ),
    );
  }
}
