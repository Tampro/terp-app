import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/repositories/review_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class ReviewRepository implements ReviewRepositoryInterface {
  final ApiClient apiClient;
  ReviewRepository({required this.apiClient});

  static ReviewModel _review(dynamic d) =>
      d is Map<String, dynamic> ? ReviewModel.fromJson(d) : const ReviewModel();

  @override
  Future<ApiResult<ReviewModel>> write(ReviewWriteBody body) =>
      apiClient.postData(AppConstants.reviews, body.toJson(), parse: _review);

  @override
  Future<ApiResult<IPage<ReviewModel>>> getMine(int page, int size) =>
      apiClient.getData(
        AppConstants.myReviews,
        query: {'page': page, 'size': size},
        parse: ReviewModel.pageFromJson,
      );

  @override
  Future<ApiResult<ReviewModel>> edit(String id, int rating, String content) =>
      apiClient.putData(AppConstants.review(id), {
        'rating': rating,
        'content': content,
      }, parse: _review);

  @override
  Future<ApiResult<dynamic>> delete(String id) =>
      apiClient.deleteData(AppConstants.review(id));

  @override
  Future<ApiResult<ItemReviewsModel>> getForItem(
    String itemId,
    ReviewSort sort,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.itemReviews(itemId),
    query: {'sort': sort.apiValue, 'page': page, 'size': size},
    parse: (d) => d is Map<String, dynamic>
        ? ItemReviewsModel.fromJson(d)
        : const ItemReviewsModel(),
  );

  @override
  Future<ApiResult<IPage<ReviewableModel>>> getReviewable(int page, int size) =>
      apiClient.getData(
        AppConstants.reviewableItems,
        query: {'page': page, 'size': size},
        parse: ReviewableModel.pageFromJson,
      );
}
