import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/features/inquiry/widgets/question_tile_widget.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/features/review/widgets/review_card_widget.dart';
import 'package:homeplus_express/features/review/widgets/review_summary_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-13 on the item page: review summary + the latest reviews, the latest product questions, links to the full lists.
/// The backend shows both to shop members only (ORD_001), so others get a hint instead.
class ItemFeedbackWidget extends StatefulWidget {
  final String itemId;
  final String storeId;
  final String? itemName;
  const ItemFeedbackWidget({
    super.key,
    required this.itemId,
    required this.storeId,
    this.itemName,
  });

  @override
  State<ItemFeedbackWidget> createState() => _ItemFeedbackWidgetState();
}

class _ItemFeedbackWidgetState extends State<ItemFeedbackWidget> {
  static const int _preview = 3;

  final AuthController _auth = Get.find();
  ApiResult<ItemReviewsModel>? _reviews;
  ApiResult<IPage<QuestionModel>>? _questions;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (_auth.isMember) _load();
  }

  Future<void> _load() async {
    _loaded = true;
    final results = await Future.wait([
      Get.find<ReviewServiceInterface>().getForItem(
        widget.itemId,
        0,
        size: _preview,
      ),
      Get.find<InquiryServiceInterface>().getItemQuestions(
        widget.itemId,
        0,
        size: _preview,
      ),
    ]);
    if (!mounted) return;
    setState(() {
      _reviews = results[0] as ApiResult<ItemReviewsModel>;
      _questions = results[1] as ApiResult<IPage<QuestionModel>>;
    });
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AuthController>(
    builder: (auth) {
      if (!auth.isMember) {
        return Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Text(
            'rv_members_only'.tr,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }
      if (!_loaded) _load();
      final reviews = _reviews?.data;
      final questions = _questions?.data;
      return Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(
              'rv_title'.tr,
              reviews == null || reviews.summary.count == 0
                  ? null
                  : 'rv_all'.trParams({'n': '${reviews.summary.count}'}),
              () => Get.toNamed(RouteHelper.getItemReviewsRoute(widget.itemId)),
            ),
            if (reviews != null) ...[
              ReviewSummaryWidget(summary: reviews.summary),
              if (reviews.reviews.content.isEmpty)
                Text('rv_empty'.tr)
              else
                for (final r in reviews.reviews.content)
                  ReviewCardWidget(review: r),
            ],
            const SizedBox(height: Dimensions.paddingSizeLarge),
            _header(
              'iq_product_questions'.tr,
              'iq_ask_product'.tr,
              () => Get.toNamed(
                RouteHelper.getItemQuestionsRoute(
                  widget.itemId,
                  storeId: widget.storeId,
                  itemName: widget.itemName,
                ),
              ),
            ),
            if (questions != null)
              if (questions.content.isEmpty)
                Text('iq_no_questions'.tr)
              else
                for (final q in questions.content)
                  QuestionTileWidget(question: q),
          ],
        ),
      );
    },
  );

  Widget _header(String title, String? action, VoidCallback onTap) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action)),
    ],
  );
}
