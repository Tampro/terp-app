import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/services/review_service.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-13 my reviews (paged, edit / delete), the items I can still review (all orders, and one order's for its detail
/// screen) and the write / edit form.
class ReviewController extends GetxController {
  final ReviewServiceInterface reviewService;
  ReviewController({required this.reviewService});

  late final Paginator<ReviewModel> mine = Paginator(reviewService.getMine);
  late final Paginator<ReviewableModel> reviewable = Paginator(
    reviewService.getReviewable,
  );

  /// Order whose reviewable item ids are in [orderReviewable].
  String? reviewableOrderNo;

  /// Item ids of [reviewableOrderNo] that can be reviewed; null when not loaded or the call failed (then the order
  /// screen falls back to offering a review on every delivered line and lets the backend refuse).
  Set<String>? orderReviewable;

  /// Loads [orderReviewable] for [orderNo]. A failure is silent: the order screen keeps its fallback.
  Future<void> loadOrderReviewable(String orderNo) async {
    if (reviewableOrderNo != orderNo) orderReviewable = null;
    reviewableOrderNo = orderNo;
    final r = await reviewService.reviewableItemIds(orderNo);
    if (reviewableOrderNo != orderNo) return;
    orderReviewable = r.isSuccess ? r.data : null;
    update();
  }

  bool isSubmitting = false;
  final Set<String> deleting = {};

  /// Write ([id] null: needs [orderNo] + [itemId]) or edit mine. True when saved.
  Future<bool> submit({
    String? id,
    String? orderNo,
    String? itemId,
    required int rating,
    required String content,
  }) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    update();
    final ApiResult<ReviewModel> r;
    if (id != null) {
      r = await reviewService.edit(id, rating, content);
    } else {
      r = await reviewService.write(
        ReviewWriteBody(
          orderNo: orderNo ?? '',
          itemId: itemId ?? '',
          rating: rating,
          content: content,
        ),
      );
    }
    isSubmitting = false;
    update();
    if (!r.isSuccess) {
      _fail(r);
      return false;
    }
    if (mine.items != null) mine.refresh();
    if (id == null) {
      // A written item leaves both reviewable lists.
      if (reviewable.items != null) reviewable.refresh();
      if (orderNo != null && orderNo == reviewableOrderNo) {
        orderReviewable?.remove(itemId);
        update();
      }
    }
    return true;
  }

  Future<bool> delete(ReviewModel review) async {
    final id = review.id;
    if (id == null || deleting.contains(id)) return false;
    deleting.add(id);
    update();
    final r = await reviewService.delete(id);
    deleting.remove(id);
    update();
    if (!r.isSuccess) {
      ApiChecker.checkApi(r);
      return false;
    }
    mine.refresh();
    // A deleted review can be written again while the window is open.
    if (reviewable.items != null) reviewable.refresh();
    final no = reviewableOrderNo;
    if (no != null && review.orderNo == no) loadOrderReviewable(no);
    return true;
  }

  static void _fail(ApiResult<dynamic> r) {
    if (r.code == ReviewService.localProblemCode) {
      showCustomSnackBar(r.message?.tr);
    } else {
      ApiChecker.checkApi(r);
    }
  }

  @override
  void onClose() {
    mine.dispose();
    reviewable.dispose();
    super.onClose();
  }
}
