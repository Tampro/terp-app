import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/features/review/controllers/review_controller.dart';
import 'package:homeplus_express/features/review/domain/services/review_service.dart';
import 'package:homeplus_express/features/review/widgets/star_rating_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-13 write a review (orderNo + itemId of a delivered order line) or edit mine (id + current rating / content).
class ReviewWriteScreen extends StatefulWidget {
  final String? id;
  final String? orderNo;
  final String? itemId;
  final String? itemName;
  final int rating;
  final String content;

  const ReviewWriteScreen({
    super.key,
    this.id,
    this.orderNo,
    this.itemId,
    this.itemName,
    this.rating = 0,
    this.content = '',
  });

  @override
  State<ReviewWriteScreen> createState() => _ReviewWriteScreenState();
}

class _ReviewWriteScreenState extends State<ReviewWriteScreen> {
  final ReviewController _controller = Get.find();
  late final TextEditingController _content = TextEditingController(
    text: widget.content,
  );
  late int _rating = widget.rating;

  bool get _editing => widget.id != null;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await _controller.submit(
      id: widget.id,
      orderNo: widget.orderNo,
      itemId: widget.itemId,
      rating: _rating,
      content: _content.text,
    );
    if (ok && mounted) Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_editing ? 'rv_edit_title'.tr : 'rv_write_title'.tr),
    ),
    body: MemberGateWidget(
      builder: (_) => ListView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        children: [
          if (widget.itemName != null)
            Text(widget.itemName!, style: robotoBold),
          StarRatingWidget(
            rating: _rating,
            size: 32,
            onChanged: (v) => setState(() => _rating = v),
          ),
          Text(
            _editing ? 'rv_edit_rule'.tr : 'rv_write_rule'.tr,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          TextField(
            controller: _content,
            maxLength: ReviewService.contentMax,
            minLines: 4,
            maxLines: 10,
            decoration: InputDecoration(
              labelText: 'rv_content'.tr,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          GetBuilder<ReviewController>(
            builder: (c) => CustomButtonWidget(
              buttonText: _editing ? 'common_save'.tr : 'rv_submit'.tr,
              isLoading: c.isSubmitting,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    ),
  );
}
