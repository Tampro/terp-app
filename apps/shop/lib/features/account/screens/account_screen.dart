import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/features/account/widgets/mileage_balance_widget.dart';
import 'package:homeplus_express/features/app_version/controllers/app_version_controller.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/language/widgets/language_switch_widget.dart';
import 'package:homeplus_express/features/loyalty/widgets/grade_card_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('tab_account'.tr)),
    body: GetBuilder<AuthController>(
      builder: (auth) {
        final state = auth.state;
        return ListView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          children: [
            if (state.status == AuthStatus.guest) ...[
              Text('account_guest'.tr),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              CustomButtonWidget(
                buttonText: 'account_login'.tr,
                icon: Icons.login,
                isLoading: auth.isLoading,
                onPressed: auth.login,
              ),
            ] else ...[
              Text(
                state.displayName ?? 'account_member'.tr,
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeExtraLarge,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              if (state.status == AuthStatus.member)
                Text(
                  'account_member_since'.trParams({
                    'date': DateConverterHelper.dateToDisplay(
                      state.member?.joinedAt,
                    ),
                  }),
                )
              else ...[
                Text('account_not_member'.tr),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                CustomButtonWidget(
                  buttonText: 'join_submit'.tr,
                  onPressed: () => Get.toNamed(RouteHelper.getJoinRoute()),
                ),
              ],
            ],
            if (auth.isMember) ...[
              const SizedBox(height: Dimensions.paddingSizeDefault),
              const GradeCardWidget(),
              const MileageBalanceWidget(),
              Card(
                child: Column(
                  children: [
                    _link(
                      Icons.receipt_long_outlined,
                      'ord_title'.tr,
                      RouteHelper.getOrdersRoute(),
                    ),
                    _link(
                      Icons.location_on_outlined,
                      'addr_title'.tr,
                      RouteHelper.getAddressesRoute(),
                    ),
                    _link(
                      Icons.favorite_border,
                      'wish_title'.tr,
                      RouteHelper.getWishlistRoute(),
                    ),
                    _link(
                      Icons.replay_outlined,
                      'freq_title'.tr,
                      RouteHelper.getFrequentItemsRoute(),
                    ),
                    _link(
                      Icons.notifications_active_outlined,
                      'rs_title'.tr,
                      RouteHelper.getRestockAlertsRoute(),
                    ),
                    _link(
                      Icons.local_offer_outlined,
                      'coupon_wallet'.tr,
                      RouteHelper.getCouponsRoute(),
                    ),
                    _link(
                      Icons.savings_outlined,
                      'mil_title'.tr,
                      RouteHelper.getMileageRoute(),
                    ),
                    _link(
                      Icons.assignment_return_outlined,
                      'as_mine_title'.tr,
                      RouteHelper.getMyAftersaleRoute(),
                    ),
                    _link(
                      Icons.rate_review_outlined,
                      'rv_mine'.tr,
                      RouteHelper.getMyReviewsRoute(),
                    ),
                    _link(
                      Icons.question_answer_outlined,
                      'iq_mine'.tr,
                      RouteHelper.getInquiriesRoute(),
                    ),
                    _link(
                      Icons.notifications_outlined,
                      'pref_title'.tr,
                      RouteHelper.getNotificationSettingsRoute(),
                    ),
                    _link(
                      Icons.group_add_outlined,
                      'ref_title'.tr,
                      RouteHelper.getReferralRoute(),
                    ),
                    _link(
                      Icons.privacy_tip_outlined,
                      'pv_title'.tr,
                      RouteHelper.getPrivacyHistoryRoute(),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Card(
              child: Column(
                children: [
                  _link(
                    Icons.campaign_outlined,
                    'notice_title'.tr,
                    RouteHelper.getNoticesRoute(),
                  ),
                  _link(
                    Icons.support_agent_outlined,
                    'help_title'.tr,
                    RouteHelper.getSupportRoute(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Text('language'.tr, style: robotoMedium),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            const LanguageSwitchWidget(),
            if (state.status != AuthStatus.guest) ...[
              const SizedBox(height: Dimensions.paddingSizeLarge),
              CustomButtonWidget(
                buttonText: 'account_logout'.tr,
                outlined: true,
                onPressed: auth.logout,
              ),
            ],
            const SizedBox(height: Dimensions.paddingSizeLarge),
            GetBuilder<AppVersionController>(
              initState: (_) =>
                  Get.find<AppVersionController>().loadCurrentVersion(),
              builder: (v) => Text(
                'ver_app_version'.trParams({
                  'version': v.currentVersion ?? '-',
                }),
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _link(IconData icon, String title, String route) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Get.toNamed(route),
  );
}
