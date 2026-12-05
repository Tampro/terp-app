import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/mypage_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// G-12 personal-data usage history (개인정보 이용 내역), newest first, dates in Asia/Seoul. Third-party provision and
/// entrustment are not recorded by the backend yet; the footer says so.
class PrivacyHistoryScreen extends StatefulWidget {
  const PrivacyHistoryScreen({super.key});

  @override
  State<PrivacyHistoryScreen> createState() => _PrivacyHistoryScreenState();
}

class _PrivacyHistoryScreenState extends State<PrivacyHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<MyPageController>().loadPrivacy();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('pv_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<MyPageController>(
        builder: (c) {
          final rows = c.privacy;
          if (rows == null || (c.privacyLoading && rows.isEmpty)) {
            if (c.privacyFailed) {
              return StateMessageWidget(
                message: 'common_error'.tr,
                icon: Icons.error_outline,
                onRetry: c.loadPrivacy,
              );
            }
            return const Center(child: CustomLoaderWidget());
          }
          final note = Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Text(
              'pv_note'.tr,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
          return RefreshIndicator(
            onRefresh: c.loadPrivacy,
            child: rows.isEmpty
                ? StateMessageWidget(message: 'pv_empty'.tr)
                : ListView.separated(
                    itemCount: rows.length + 1,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) =>
                        i == rows.length ? note : _EventTile(event: rows[i]),
                  ),
          );
        },
      ),
    ),
  );
}

class _EventTile extends StatelessWidget {
  final PrivacyEventModel event;
  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final version = event.version;
    return ListTile(
      leading: const Icon(Icons.privacy_tip_outlined),
      title: Text(event.type.labelKey.tr),
      subtitle: Text(
        [
          DateConverterHelper.dateTimeToDisplay(event.at),
          ?event.source?.labelKey.tr,
          if (version != null && version.isNotEmpty)
            'pref_terms_version'.trParams({'version': version}),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
}
