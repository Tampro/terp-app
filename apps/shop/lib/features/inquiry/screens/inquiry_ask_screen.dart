import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/features/inquiry/controllers/inquiry_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';
import 'package:homeplus_express/features/inquiry/widgets/inquiry_photos_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-13 ask a question. 1:1 (category + title + text, optionally about [orderNo]) or about an item ([storeId] +
/// [itemId]: public with a masked name, optionally secret).
class InquiryAskScreen extends StatefulWidget {
  final InquiryKind kind;
  final String? orderNo;
  final String? storeId;
  final String? itemId;
  final String? itemName;

  const InquiryAskScreen({
    super.key,
    this.kind = InquiryKind.oneToOne,
    this.orderNo,
    this.storeId,
    this.itemId,
    this.itemName,
  });

  @override
  State<InquiryAskScreen> createState() => _InquiryAskScreenState();
}

class _InquiryAskScreenState extends State<InquiryAskScreen> {
  final InquiryController _controller = Get.find();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _body = TextEditingController();
  InquiryCategory? _category;
  bool _secret = false;

  bool get _product => widget.kind == InquiryKind.product;

  @override
  void initState() {
    super.initState();
    if (widget.orderNo != null) _category = InquiryCategory.order;
    _controller.pendingPhotos.clear();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final ok = await _controller.ask(
      AskInquiryBody(
        kind: widget.kind,
        category: _category,
        title: _title.text,
        body: _body.text,
        orderNo: widget.orderNo,
        storeId: widget.storeId,
        itemId: widget.itemId,
        secret: _secret,
      ),
    );
    if (ok && mounted) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_product ? 'iq_ask_product'.tr : 'iq_ask_one_to_one'.tr),
    ),
    body: MemberGateWidget(
      builder: (_) => ListView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        children: [
          if (widget.itemName != null)
            Text(widget.itemName!, style: robotoBold),
          if (widget.orderNo != null)
            Text('iq_about_order'.trParams({'no': widget.orderNo!})),
          if (_product)
            Text(
              'iq_product_rule'.tr,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            DropdownButtonFormField<InquiryCategory>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: 'iq_category'.tr,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final c in InquiryCategory.values)
                  DropdownMenuItem(value: c, child: Text(c.labelKey.tr)),
              ],
              onChanged: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            TextField(
              controller: _title,
              maxLength: InquiryService.titleMax,
              decoration: InputDecoration(
                labelText: 'iq_title_label'.tr,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: Dimensions.paddingSizeSmall),
          TextField(
            controller: _body,
            maxLength: InquiryService.maxBody(widget.kind),
            minLines: 4,
            maxLines: 10,
            decoration: InputDecoration(
              labelText: 'iq_body'.tr,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_product)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _secret,
              title: Text('iq_secret'.tr),
              onChanged: (v) => setState(() => _secret = v),
            ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            'iq_photos_hint'.trParams({'max': '${InquiryService.maxPhotos}'}),
            style: robotoBold,
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          GetBuilder<InquiryController>(
            builder: (c) => InquiryPhotosWidget(
              photos: [
                for (final p in c.pendingPhotos)
                  InquiryPhotoThumb(bytes: p.bytes, label: p.fileName),
              ],
              busy: c.isSubmitting,
              onAdd: c.pendingPhotos.length < InquiryService.maxPhotos
                  ? c.addPendingPhoto
                  : null,
              onRemove: c.removePendingPhoto,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          GetBuilder<InquiryController>(
            builder: (c) => CustomButtonWidget(
              buttonText: 'iq_send'.tr,
              isLoading: c.isSubmitting,
              onPressed: _send,
            ),
          ),
        ],
      ),
    ),
  );
}
