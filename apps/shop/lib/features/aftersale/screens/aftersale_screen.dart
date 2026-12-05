import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/aftersale/controllers/aftersale_controller.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/widgets/aftersale_request_card_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-12 returns / exchanges of one delivered order: the requests made so far and the two request buttons. The backend
/// has no "my returns" list across orders, no detail and no cancel: only this per-order list.
class AftersaleScreen extends StatefulWidget {
  final String orderNo;
  const AftersaleScreen({super.key, required this.orderNo});

  @override
  State<AftersaleScreen> createState() => _AftersaleScreenState();
}

class _AftersaleScreenState extends State<AftersaleScreen> {
  final AftersaleController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.getRequests(widget.orderNo);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('as_my_requests'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<AftersaleController>(
        builder: (c) {
          final list = c.requests;
          if (list == null && c.isLoading) {
            return const CustomShimmerListWidget();
          }
          return RefreshIndicator(
            onRefresh: () => c.getRequests(widget.orderNo),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              children: [
                Text('as_window'.tr),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Row(
                  children: [
                    for (final kind in AftersaleKind.values) ...[
                      if (kind != AftersaleKind.values.first)
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                      Expanded(
                        child: CustomButtonWidget(
                          buttonText: kind == AftersaleKind.ret
                              ? 'as_return'.tr
                              : 'as_exchange'.tr,
                          outlined: kind == AftersaleKind.exchange,
                          onPressed: () => Get.toNamed(
                            RouteHelper.getAftersaleRequestRoute(
                              widget.orderNo,
                              kind,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                if (list == null && c.error != null)
                  StateMessageWidget(
                    icon: Icons.cloud_off_outlined,
                    message: c.error!.isNetworkError
                        ? 'common_offline'.tr
                        : (c.error!.message ?? 'common_error'.tr),
                    onRetry: () => c.getRequests(widget.orderNo),
                  )
                else
                  for (final r in list ?? const <AftersaleRequestModel>[])
                    AftersaleRequestCardWidget(request: r),
              ],
            ),
          );
        },
      ),
    ),
  );
}
