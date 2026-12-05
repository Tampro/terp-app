import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/repositories/review_repository_interface.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// C-13 reviews (order-service CustomerReviewController). One per item of a DELIVERED order within 30 days
/// (REV_001..004), content 10–1000, edit once within 7 days (REV_005), not while hidden (REV_006), banned words
/// (REV_009). Every call needs a shop member (ORD_001), the item list included.
class ReviewService implements ReviewServiceInterface {
  static const int contentMin = 10;
  static const int contentMax = 1000;
  static const String localProblemCode = 'APP_VALIDATION';

  /// The reviewable list is read in pages of [reviewablePageSize] (the backend's page cap is 100), up to this many.
  static const int reviewableMaxPages = 5;
  static const int reviewablePageSize = 100;

  final ReviewRepositoryInterface reviewRepository;
  ReviewService({required this.reviewRepository});

  /// i18n key of what is wrong, or null.
  static String? problem(int rating, String content) {
    if (rating < 1 || rating > 5) return 'rv_pick_rating';
    final n = content.trim().length;
    if (n < contentMin || n > contentMax) return 'rv_too_short';
    return null;
  }

  static ApiResult<T> _refuse<T>(String key) => ApiResult(
    statusCode: 400,
    result: false,
    code: localProblemCode,
    message: key,
  );

  @override
  Future<ApiResult<ReviewModel>> write(ReviewWriteBody body) async {
    final p = problem(body.rating, body.content);
    return p != null ? _refuse(p) : reviewRepository.write(body);
  }

  @override
  Future<ApiResult<ReviewModel>> edit(
    String id,
    int rating,
    String content,
  ) async {
    final p = problem(rating, content);
    return p != null
        ? _refuse(p)
        : reviewRepository.edit(id, rating, content.trim());
  }

  @override
  Future<ApiResult<IPage<ReviewModel>>> getMine(int page) =>
      reviewRepository.getMine(page, AppConstants.pageSize);

  @override
  Future<ApiResult<dynamic>> delete(String id) => reviewRepository.delete(id);

  @override
  Future<ApiResult<IPage<ReviewableModel>>> getReviewable(int page) =>
      reviewRepository.getReviewable(page, AppConstants.pageSize);

  @override
  Future<ApiResult<Set<String>>> reviewableItemIds(String orderNo) async {
    final ids = <String>{};
    for (var page = 0; page < reviewableMaxPages; page++) {
      final r = await reviewRepository.getReviewable(page, reviewablePageSize);
      if (!r.isSuccess) {
        return ApiResult(
          statusCode: r.statusCode,
          result: false,
          code: r.code,
          message: r.message,
          errors: r.errors,
        );
      }
      final data = r.data ?? const IPage<ReviewableModel>();
      for (final i in data.content) {
        final id = i.itemId;
        if (i.orderNo == orderNo && id != null) ids.add(id);
      }
      if (data.last || data.content.isEmpty) break;
    }
    return ApiResult(statusCode: 200, data: ids);
  }

  @override
  Future<ApiResult<ItemReviewsModel>> getForItem(
    String itemId,
    int page, {
    ReviewSort sort = ReviewSort.newest,
    int? size,
  }) => reviewRepository.getForItem(
    itemId,
    sort,
    page,
    (size ?? AppConstants.pageSize).clamp(
      1,
      AppConstants.itemReviewsMaxPageSize,
    ),
  );
}
