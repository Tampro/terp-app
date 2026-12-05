import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';

abstract class ReviewRepositoryInterface {
  Future<ApiResult<ReviewModel>> write(ReviewWriteBody body);
  Future<ApiResult<IPage<ReviewModel>>> getMine(int page, int size);
  Future<ApiResult<ReviewModel>> edit(String id, int rating, String content);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<IPage<ReviewableModel>>> getReviewable(int page, int size);
  Future<ApiResult<ItemReviewsModel>> getForItem(
    String itemId,
    ReviewSort sort,
    int page,
    int size,
  );
}
