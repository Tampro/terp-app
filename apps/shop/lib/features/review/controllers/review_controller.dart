import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/services/review_service.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-13 my reviews (paged, edit / delete) and the write / edit form.
class ReviewController extends GetxController {
  final ReviewServiceInterface reviewService;
  ReviewController({required this.reviewService});

  late final Paginator<ReviewModel> mine = Paginator(reviewService.getMine);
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
    super.onClose();
  }
}
