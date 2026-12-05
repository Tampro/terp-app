import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/inquiry/controllers/inquiry_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';
import 'package:homeplus_express/features/inquiry/widgets/inquiry_photos_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-13 one of my questions with its answer; edit, add / remove photos and delete while it is still OPEN.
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

  Future<void> _deletePhoto(String photoId) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        content: Text('iq_photo_delete_confirm'.tr),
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
    if (ok == true) await _controller.deletePhoto(photoId);
  }

  Future<void> _edit(InquiryModel q) async {
    final start = EditInquiryBody.of(q);
    final title = TextEditingController(text: start.title ?? '');
    final body = TextEditingController(text: start.body);
    var category = start.category;
    var secret = start.secret;
    final oneToOne = start.kind == InquiryKind.oneToOne;
    await Get.dialog<void>(
      StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('iq_edit'.tr),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (oneToOne) ...[
                  DropdownButtonFormField<InquiryCategory>(
                    initialValue: category,
                    decoration: InputDecoration(labelText: 'iq_category'.tr),
                    items: [
                      for (final c in InquiryCategory.values)
                        DropdownMenuItem(value: c, child: Text(c.labelKey.tr)),
                    ],
                    onChanged: (c) => setLocal(() => category = c),
                  ),
                  TextField(
                    controller: title,
                    maxLength: InquiryService.titleMax,
                    decoration: InputDecoration(labelText: 'iq_title_label'.tr),
                  ),
                ],
                TextField(
                  controller: body,
                  maxLength: InquiryService.maxBody(start.kind),
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: 'iq_body'.tr),
                ),
                if (!oneToOne)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: secret,
                    title: Text('iq_secret'.tr),
                    onChanged: (v) => setLocal(() => secret = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('common_cancel'.tr),
            ),
            GetBuilder<InquiryController>(
              builder: (c) => FilledButton(
                onPressed: c.isSubmitting
                    ? null
                    : () async {
                        final ok = await c.edit(
                          EditInquiryBody(
                            kind: start.kind,
                            category: category,
                            title: title.text,
                            body: body.text,
                            secret: secret,
                          ),
                        );
                        if (ok) Get.back();
                      },
                child: Text('iq_save'.tr),
              ),
            ),
          ],
        ),
      ),
    );
    // The controllers are left to the GC: the dialog's closing animation may still read them.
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
          if (q.photos.isNotEmpty || q.isOpen) ...[
            const SizedBox(height: Dimensions.paddingSizeDefault),
            InquiryPhotosWidget(
              photos: [
                for (final p in q.photos)
                  InquiryPhotoThumb(url: p.viewUrl, label: p.fileName),
              ],
              busy: c.isPhotoBusy,
              onAdd: q.isOpen && q.photos.length < InquiryService.maxPhotos
                  ? c.addPhoto
                  : null,
              onRemove: q.isOpen
                  ? (i) {
                      final id = q.photos[i].id;
                      if (id != null) _deletePhoto(id);
                    }
                  : null,
            ),
          ],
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
              buttonText: 'iq_edit'.tr,
              onPressed: () => _edit(q),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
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
