import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';

abstract class ReviewServiceInterface {
  /// Checked first (rating 1–5, content 10–1000): a refusal is [ReviewService.localProblemCode] with the i18n key in
  /// message.
  Future<ApiResult<ReviewModel>> write(ReviewWriteBody body);
  Future<ApiResult<ReviewModel>> edit(String id, int rating, String content);
  Future<ApiResult<IPage<ReviewModel>>> getMine(int page);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<ItemReviewsModel>> getForItem(
    String itemId,
    int page, {
    ReviewSort sort = ReviewSort.newest,
    int? size,
  });
}
