import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// Cart, checkout, orders, addresses and coupons need a member: a guest gets the login button, a logged-in customer who
/// has not joined the shop gets the join button. [child] is built only for members.
class MemberGateWidget extends StatelessWidget {
  final WidgetBuilder builder;
  const MemberGateWidget({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => GetBuilder<AuthController>(
    builder: (auth) {
      if (auth.isMember) return builder(context);
      final needsJoin = auth.state.status == AuthStatus.needsJoin;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(
                needsJoin ? 'gate_join_to_shop'.tr : 'gate_login_to_shop'.tr,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              CustomButtonWidget(
                buttonText: needsJoin ? 'join_submit'.tr : 'account_login'.tr,
                isLoading: auth.isLoading,
                onPressed: needsJoin
                    ? () => Get.toNamed(RouteHelper.getJoinRoute())
                    : auth.login,
              ),
            ],
          ),
        ),
      );
    },
  );
}
