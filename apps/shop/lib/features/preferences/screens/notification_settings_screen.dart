import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/preferences/controllers/preferences_controller.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// AP-04 notification settings (members only).
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<PreferencesController>().load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('pref_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<PreferencesController>(
        builder: (c) {
          final p = c.preferences;
          if (p == null) {
            if (c.isLoading) return const Center(child: CustomLoaderWidget());
            return StateMessageWidget(
              message: 'common_error'.tr,
              icon: Icons.error_outline,
              onRetry: c.load,
            );
          }
          final note = Theme.of(context).textTheme.bodySmall;
          return RefreshIndicator(
            onRefresh: c.load,
            child: ListView(
              padding: const EdgeInsets.symmetric(
                vertical: Dimensions.paddingSizeSmall,
              ),
              children: [
                SwitchListTile(
                  value: true,
                  onChanged: null,
                  title: Text('pref_push_order'.tr),
                  subtitle: Text('pref_push_order_note'.tr),
                ),
                const Divider(),
                SwitchListTile(
                  value: p.marketingAgreed,
                  onChanged: c.isSaving ? null : c.setMarketing,
                  title: Text('pref_marketing'.tr),
                  subtitle: Text(
                    p.marketingAgreed && p.marketingAgreedAt != null
                        ? 'pref_agreed_at'.trParams({
                            'date': DateConverterHelper.dateTimeToDisplay(
                              p.marketingAgreedAt,
                            ),
                          })
                        : 'pref_marketing_note'.tr,
                  ),
                ),
                SwitchListTile(
                  value: p.pushMarketing,
                  onChanged: c.isSaving || !p.marketingAgreed
                      ? null
                      : c.setPushMarketing,
                  title: Text('pref_push_marketing'.tr),
                  subtitle: Text(
                    !p.marketingAgreed
                        ? 'pref_push_marketing_needs_consent'.tr
                        : p.pushMarketing && p.pushMarketingAt != null
                        ? 'pref_agreed_at'.trParams({
                            'date': DateConverterHelper.dateTimeToDisplay(
                              p.pushMarketingAt,
                            ),
                          })
                        : 'pref_push_marketing_note'.tr,
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('pref_history'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Get.toNamed(RouteHelper.getConsentHistoryRoute()),
                ),
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: Text(
                    'pref_footer_note'.tr,
                    style: note ?? robotoRegular,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
