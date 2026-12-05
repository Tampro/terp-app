import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/inquiry/controllers/inquiry_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-13 one of my questions with its answer; delete while it is still OPEN.
class InquiryDetailScreen extends StatefulWidget {
  final String inquiryId;
  const InquiryDetailScreen({super.key, required this.inquiryId});

  @override
  State<InquiryDetailScreen> createState() => _InquiryDetailScreenState();
}

class _InquiryDetailScreenState extends State<InquiryDetailScreen> {
  final InquiryController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.getInquiry(widget.inquiryId);
  }

  Future<void> _delete() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        content: Text('iq_delete_confirm'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_delete'.tr),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final deleted = await _controller.delete(widget.inquiryId);
    if (deleted && mounted) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('iq_mine'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<InquiryController>(
        builder: (c) {
          final q = c.inquiry;
          if (q == null && c.isLoading) return const CustomShimmerListWidget();
          if (q == null) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: c.error?.isNetworkError == true
                  ? 'common_offline'.tr
                  : (c.error?.message ?? 'common_error'.tr),
              onRetry: () => c.getInquiry(widget.inquiryId),
            );
          }
          return _body(context, c, q);
        },
      ),
    ),
  );

  Widget _body(BuildContext context, InquiryController c, InquiryModel q) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final kind = InquiryKind.fromApi(q.kind);
    final category = InquiryCategory.fromApi(q.category);
    return RefreshIndicator(
      onRefresh: () => c.getInquiry(widget.inquiryId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        children: [
          Text(
            [
              kind?.labelKey.tr,
              category?.labelKey.tr,
              InquiryStatus.labelKey(q.status)?.tr,
            ].whereType<String>().join(' · '),
            style: muted,
          ),
          if (q.title != null)
            Text(
              q.title!,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
          if (q.itemName != null) Text(q.itemName!, style: muted),
          if (q.orderNo != null)
            Text('iq_about_order'.trParams({'no': q.orderNo!}), style: muted),
          Text(
            DateConverterHelper.dateTimeToDisplay(q.createdDate),
            style: muted,
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          SelectableText(q.body ?? ''),
          for (final p in q.photos)
            Text(
              p.viewUrl == null
                  ? 'iq_photo_unavailable'.tr
                  : (p.fileName ?? '-'),
              style: muted,
            ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          if (q.answer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('iq_answer'.tr, style: robotoBold),
                    Text(
                      DateConverterHelper.dateTimeToDisplay(q.answeredAt),
                      style: muted,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    SelectableText(q.answer!),
                  ],
                ),
              ),
            )
          else
            Text('iq_waiting'.tr, style: muted),
          if (q.isOpen) ...[
            const SizedBox(height: Dimensions.paddingSizeDefault),
            CustomButtonWidget(
              buttonText: 'common_delete'.tr,
              outlined: true,
              isLoading: c.isDeleting,
              onPressed: _delete,
            ),
          ],
        ],
      ),
    );
  }
}
