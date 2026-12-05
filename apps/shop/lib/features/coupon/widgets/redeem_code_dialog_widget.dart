import 'package:get/get.dart';
import 'package:homeplus_express/features/coupon/controllers/coupon_controller.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service.dart';
import 'package:homeplus_express/util/material.dart';

/// Redeem a one-time coupon code (POST me('/coupons/redeem')). Closes with true when redeemed.
class RedeemCodeDialogWidget extends StatefulWidget {
  const RedeemCodeDialogWidget({super.key});

  @override
  State<RedeemCodeDialogWidget> createState() => _RedeemCodeDialogWidgetState();
}

class _RedeemCodeDialogWidgetState extends State<RedeemCodeDialogWidget> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit(CouponController c) async {
    if (await c.redeem(_code.text) && mounted) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) => GetBuilder<CouponController>(
    builder: (c) => AlertDialog(
      title: Text('coupon_redeem'.tr),
      content: TextField(
        controller: _code,
        autofocus: true,
        maxLength: CouponService.codeMax,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'coupon_code'.tr,
          hintText: 'coupon_code_hint'.tr,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(c),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text('common_cancel'.tr),
        ),
        FilledButton(
          onPressed: c.isRedeeming ? null : () => _submit(c),
          child: Text('coupon_redeem_submit'.tr),
        ),
      ],
    ),
  );
}
