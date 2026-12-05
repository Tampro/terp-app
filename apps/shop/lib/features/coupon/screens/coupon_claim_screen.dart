import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/coupon/controllers/coupon_controller.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/widgets/coupon_card_widget.dart';
import 'package:homeplus_express/features/coupon/widgets/redeem_code_dialog_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// C-14 "get coupons": DOWNLOAD coupons issuing now, with a claim button (claimed once held).
class CouponClaimScreen extends StatefulWidget {
  const CouponClaimScreen({super.key});

  @override
  State<CouponClaimScreen> createState() => _CouponClaimScreenState();
}

class _CouponClaimScreenState extends State<CouponClaimScreen> {
  final CouponController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.claimable.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('coupon_get'.tr),
      actions: [
        IconButton(
          tooltip: 'coupon_redeem'.tr,
          icon: const Icon(Icons.qr_code_2),
          onPressed: () => Get.dialog<bool>(const RedeemCodeDialogWidget()),
        ),
      ],
    ),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<ClaimableCouponModel>(
        paginator: _controller.claimable,
        grid: false,
        emptyMessage: 'coupon_claimable_empty'.tr,
        itemBuilder: (context, c) => GetBuilder<CouponController>(
          builder: (controller) {
            final claimed = controller.isClaimed(c);
            final busy = controller.claiming.contains(c.id);
            return CouponCardWidget(
              coupon: c.coupon,
              footer: [
                if (c.validityType == 'DAYS' && c.validityDays != null)
                  'coupon_validity_days'.trParams({'n': '${c.validityDays}'})
                else if (c.endsAt != null)
                  'coupon_valid_until'.trParams({
                    'date': DateConverterHelper.dateToDisplay(c.endsAt),
                  }),
              ],
              trailing: claimed
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check),
                      label: Text('coupon_claimed_label'.tr),
                    )
                  : FilledButton(
                      onPressed: busy ? null : () => controller.claim(c),
                      child: Text('coupon_claim'.tr),
                    ),
            );
          },
        ),
      ),
    ),
  );
}
