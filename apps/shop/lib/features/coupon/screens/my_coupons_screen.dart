import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/coupon/controllers/coupon_controller.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/widgets/coupon_card_widget.dart';
import 'package:homeplus_express/features/coupon/widgets/redeem_code_dialog_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// C-14 my coupons: USABLE / USED / EXPIRED tabs, "get coupons" and "redeem a code".
class MyCouponsScreen extends StatefulWidget {
  const MyCouponsScreen({super.key});

  @override
  State<MyCouponsScreen> createState() => _MyCouponsScreenState();
}

class _MyCouponsScreenState extends State<MyCouponsScreen>
    with SingleTickerProviderStateMixin {
  final CouponController _controller = Get.find();
  late final TabController _tabs = TabController(
    length: WalletView.values.length,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _controller.openTab(WalletView.usable, refresh: true);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        _controller.openTab(WalletView.values[_tabs.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('coupon_wallet'.tr),
      actions: [
        IconButton(
          tooltip: 'coupon_redeem'.tr,
          icon: const Icon(Icons.qr_code_2),
          onPressed: () => Get.dialog<bool>(const RedeemCodeDialogWidget()),
        ),
      ],
      bottom: TabBar(
        controller: _tabs,
        tabs: [for (final v in WalletView.values) Tab(text: v.labelKey.tr)],
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Get.toNamed(RouteHelper.getCouponClaimRoute()),
      icon: const Icon(Icons.download_outlined),
      label: Text('coupon_get'.tr),
    ),
    body: MemberGateWidget(
      builder: (_) => TabBarView(
        controller: _tabs,
        children: [
          for (final view in WalletView.values)
            PaginatedListWidget<WalletEntryModel>(
              key: PageStorageKey(view),
              paginator: _controller.wallet[view]!,
              grid: false,
              emptyMessage: 'coupon_empty'.tr,
              itemBuilder: (context, e) => CouponCardWidget(
                coupon: e.coupon,
                dimmed: view != WalletView.usable,
                footer: [
                  if (e.validUntil != null)
                    'coupon_valid_until'.trParams({
                      'date': DateConverterHelper.dateToDisplay(e.validUntil),
                    }),
                  if (e.daysLeft != null)
                    e.daysLeft == 0
                        ? 'coupon_last_day'.tr
                        : 'coupon_days_left'.trParams({'n': '${e.daysLeft}'}),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
