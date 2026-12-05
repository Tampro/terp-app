import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/mypage_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';
import 'package:share_plus/share_plus.dart';

/// P9 referral (친구 추천, G-11): my code (copy / share), the reward rules, the members who used my code, and the form
/// to apply a friend's code (once, before the first paid order).
class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final MyPageController _controller = Get.find();
  final TextEditingController _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.codeError = null;
    _controller.loadReferral();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    showCustomSnackBar('ref_copied'.tr, isError: false);
  }

  Future<void> _share(String code) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: 'ref_share_text'.trParams({'code': code})),
      );
    } catch (_) {
      // The sheet failed to open or was dismissed: nothing to tell the customer.
    }
  }

  Future<void> _apply() async {
    FocusScope.of(context).unfocus();
    if (await _controller.applyCode(_code.text)) _code.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ref_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<MyPageController>(
        builder: (c) {
          final r = c.referral;
          if (r == null) {
            if (c.referralFailed) {
              return StateMessageWidget(
                message: 'common_error'.tr,
                icon: Icons.error_outline,
                onRetry: c.loadReferral,
              );
            }
            return const Center(child: CustomLoaderWidget());
          }
          return RefreshIndicator(
            onRefresh: c.loadReferral,
            child: ListView(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              children: [
                _myCode(context, r),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                _rules(context, r),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                if (c.canApplyCode) _applyForm(c) else _applied(context),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Text('ref_list'.tr, style: robotoBold),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                if (r.referrals.isEmpty)
                  Text('ref_list_empty'.tr)
                else
                  for (final e in r.referrals) _entry(context, e),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _myCode(BuildContext context, ReferralModel r) {
    final code = r.code ?? '-';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ref_my_code'.tr, style: robotoMedium),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    code,
                    style: robotoBold.copyWith(
                      fontSize: Dimensions.fontSizeOverLarge,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'ref_copy'.tr,
                  icon: const Icon(Icons.copy),
                  onPressed: r.code == null ? null : () => _copy(code),
                ),
                IconButton(
                  tooltip: 'ref_share'.tr,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: r.code == null ? null : () => _share(code),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rules(BuildContext context, ReferralModel r) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ref_rules'.tr, style: robotoMedium),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text('ref_rule_reward'.trParams({'points': '${r.rewardPoints}'})),
          Text('ref_rule_cap'.trParams({'cap': '${r.monthlyCap}'})),
          Text(
            'ref_rule_this_month'.trParams({
              'n': '${r.rewardedThisMonth}',
              'cap': '${r.monthlyCap}',
            }),
            style: robotoBold,
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(
            'ref_rule_note'.tr,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _applyForm(MyPageController c) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ref_apply_title'.tr, style: robotoMedium),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text('ref_apply_note'.tr),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          TextField(
            controller: _code,
            maxLength: AppConstants.referralCodeMax,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              labelText: 'ref_code_label'.tr,
              errorText: c.codeError?.tr,
              border: const OutlineInputBorder(),
            ),
          ),
          CustomButtonWidget(
            buttonText: 'ref_apply'.tr,
            isLoading: c.applying,
            onPressed: _apply,
          ),
        ],
      ),
    ),
  );

  Widget _applied(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(
        Icons.check_circle_outline,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text('ref_already_applied'.tr),
    ),
  );

  Widget _entry(BuildContext context, ReferralEntryModel e) {
    final scheme = Theme.of(context).colorScheme;
    final rewarded = e.status == ReferralStatus.rewarded;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        rewarded ? Icons.redeem : Icons.person_outline,
        color: rewarded ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(e.status?.labelKey.tr ?? '-'),
      subtitle: Text(
        [
          'ref_applied_at'.trParams({
            'date': DateConverterHelper.dateToDisplay(e.appliedAt),
          }),
          if (e.settledAt != null)
            'ref_settled_at'.trParams({
              'date': DateConverterHelper.dateToDisplay(e.settledAt),
            }),
        ].join(' · '),
      ),
      trailing: rewarded
          ? Text(
              '+${e.rewardPoints}P',
              style: robotoBold.copyWith(color: scheme.primary),
            )
          : null,
    );
  }
}
