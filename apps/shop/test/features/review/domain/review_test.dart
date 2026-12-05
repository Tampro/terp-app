import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/repositories/review_repository_interface.dart';
import 'package:homeplus_express/features/review/domain/services/review_service.dart';

/// CustomerReviewController.ItemReviewsDto (summary + ResponseListDto of ReviewDto).
const _itemReviews = {
  'summary': {
    'average': '4.5',
    'count': 2,
    'countByRating': {'5': 1, '4': 1},
  },
  'reviews': {
    'content': [
      {
        'id': '1',
        'itemId': '11',
        'itemName': '계란 10구',
        'orderNo': null,
        'rating': 5,
        'content': '신선하고 포장이 좋아요.',
        'author': 'H**',
        'status': 'VISIBLE',
        'hideReason': null,
        'edited': true,
        'boughtAgain': true,
        'createdDate': '2026-12-02T01:00:00Z',
      },
    ],
    'page': 0,
    'size': 20,
    'totalElements': 2,
    'totalPages': 1,
    'last': true,
  },
};

class _Repo implements ReviewRepositoryInterface {
  ReviewWriteBody? written;
  (String, int, String)? edited;
  int? itemSize;

  @override
  Future<ApiResult<ReviewModel>> write(ReviewWriteBody body) async {
    written = body;
    return const ApiResult(statusCode: 200, data: ReviewModel());
  }

  @override
  Future<ApiResult<ReviewModel>> edit(
    String id,
    int rating,
    String content,
  ) async {
    edited = (id, rating, content);
    return const ApiResult(statusCode: 200, data: ReviewModel());
  }

  @override
  Future<ApiResult<IPage<ReviewModel>>> getMine(int page, int size) async =>
      const ApiResult(statusCode: 200, data: IPage());

  @override
  Future<ApiResult<dynamic>> delete(String id) async =>
      const ApiResult(statusCode: 200);

  @override
  Future<ApiResult<ItemReviewsModel>> getForItem(
    String itemId,
    ReviewSort sort,
    int page,
    int size,
  ) async {
    itemSize = size;
    return ApiResult(
      statusCode: 200,
      data: ItemReviewsModel.fromJson(_itemReviews),
    );
  }
}

void main() {
  test('ItemReviewsDto parses summary and reviews', () {
    final m = ItemReviewsModel.fromJson(_itemReviews);
    expect(m.summary.average, 4.5);
    expect(m.summary.count, 2);
    expect(m.summary.countByRating, {5: 1, 4: 1});
    final r = m.reviews.content.single;
    expect(r.rating, 5);
    expect(r.author, 'H**');
    expect(r.edited, isTrue);
    expect(r.boughtAgain, isTrue);
    expect(r.isHidden, isFalse);
    expect(ReviewSort.highest.labelKey, 'rv_sort_highest');
  });

  test('write body sends a numeric item id and trimmed content', () {
    expect(
      const ReviewWriteBody(
        orderNo: 'HE-1',
        itemId: '11',
        rating: 4,
        content: '  좋아요 아주 좋아요 정말로  ',
      ).toJson(),
      {
        'orderNo': 'HE-1',
        'itemId': 11,
        'rating': 4,
        'content': '좋아요 아주 좋아요 정말로',
      },
    );
  });

  test('rating 1-5 and content 10-1000 are checked before sending', () async {
    expect(ReviewService.problem(0, 'x' * 20), 'rv_pick_rating');
    expect(ReviewService.problem(5, '  short  '), 'rv_too_short');
    expect(ReviewService.problem(5, 'x' * 1001), 'rv_too_short');
    expect(ReviewService.problem(3, 'x' * 10), isNull);

    final repo = _Repo();
    final service = ReviewService(reviewRepository: repo);
    final refused = await service.write(
      const ReviewWriteBody(
        orderNo: 'HE-1',
        itemId: '1',
        rating: 5,
        content: 'short',
      ),
    );
    expect(refused.code, ReviewService.localProblemCode);
    expect(refused.message, 'rv_too_short');
    expect(repo.written, isNull);

    await service.edit('9', 4, '  ten chars or more  ');
    expect(repo.edited, ('9', 4, 'ten chars or more'));
  });

  test('item reviews page size is at most 50', () async {
    final repo = _Repo();
    final service = ReviewService(reviewRepository: repo);
    await service.getForItem('11', 0, size: 500);
    expect(repo.itemSize, 50);
    await service.getForItem('11', 0);
    expect(repo.itemSize, 20);
  });
}
