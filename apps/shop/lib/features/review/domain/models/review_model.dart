import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// Order of an item's reviews (EReviewSort).
enum ReviewSort {
  newest('NEWEST'),
  highest('HIGHEST'),
  lowest('LOWEST');

  final String apiValue;
  const ReviewSort(this.apiValue);

  String get labelKey => 'rv_sort_${apiValue.toLowerCase()}';
}

/// ReviewDtos.ReviewDto. [orderNo] and [hideReason] are sent to the author only.
class ReviewModel {
  final String? id;
  final String? itemId;
  final String? itemName;
  final String? orderNo;
  final int rating;
  final String? content;

  /// Masked, e.g. H**.
  final String? author;

  /// VISIBLE | HIDDEN
  final String? status;
  final String? hideReason;
  final bool edited;
  final bool boughtAgain;
  final String? createdDate;

  const ReviewModel({
    this.id,
    this.itemId,
    this.itemName,
    this.orderNo,
    this.rating = 0,
    this.content,
    this.author,
    this.status,
    this.hideReason,
    this.edited = false,
    this.boughtAgain = false,
    this.createdDate,
  });

  bool get isHidden => status == 'HIDDEN';

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    id: JsonHelper.toStr(json['id']),
    itemId: JsonHelper.toStr(json['itemId']),
    itemName: JsonHelper.toStr(json['itemName']),
    orderNo: JsonHelper.toStr(json['orderNo']),
    rating: JsonHelper.toInt(json['rating']) ?? 0,
    content: JsonHelper.toStr(json['content']),
    author: JsonHelper.toStr(json['author']),
    status: JsonHelper.toStr(json['status']),
    hideReason: JsonHelper.toStr(json['hideReason']),
    edited: json['edited'] == true,
    boughtAgain: json['boughtAgain'] == true,
    createdDate: JsonHelper.toStr(json['createdDate']),
  );

  static IPage<ReviewModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, ReviewModel.fromJson)
      : const IPage();
}

/// ReviewDtos.ReviewableDto: an item of a delivered order with no review yet, still inside the 30-day window.
class ReviewableModel {
  final String? orderId;
  final String? orderNo;
  final String? storeName;
  final String? itemId;
  final String? itemName;
  final int quantity;
  final String? deliveredAt;

  /// Last Seoul day a review can be written (LocalDate, e.g. 2026-12-31).
  final String? reviewableUntil;

  const ReviewableModel({
    this.orderId,
    this.orderNo,
    this.storeName,
    this.itemId,
    this.itemName,
    this.quantity = 0,
    this.deliveredAt,
    this.reviewableUntil,
  });

  factory ReviewableModel.fromJson(Map<String, dynamic> json) =>
      ReviewableModel(
        orderId: JsonHelper.toStr(json['orderId']),
        orderNo: JsonHelper.toStr(json['orderNo']),
        storeName: JsonHelper.toStr(json['storeName']),
        itemId: JsonHelper.toStr(json['itemId']),
        itemName: JsonHelper.toStr(json['itemName']),
        quantity: JsonHelper.toInt(json['quantity']) ?? 0,
        deliveredAt: JsonHelper.toStr(json['deliveredAt']),
        reviewableUntil: JsonHelper.toStr(json['reviewableUntil']),
      );

  static IPage<ReviewableModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, ReviewableModel.fromJson)
      : const IPage();
}

/// ReviewDtos.SummaryDto: average (1 decimal, 0 without reviews), count, visible reviews per rating 1–5.
class ReviewSummaryModel {
  final num average;
  final int count;
  final Map<int, int> countByRating;

  const ReviewSummaryModel({
    this.average = 0,
    this.count = 0,
    this.countByRating = const {},
  });

  factory ReviewSummaryModel.fromJson(Map<String, dynamic> json) {
    final raw = JsonHelper.toMap(json['countByRating']) ?? const {};
    return ReviewSummaryModel(
      average: JsonHelper.toNum(json['average']) ?? 0,
      count: JsonHelper.toInt(json['count']) ?? 0,
      countByRating: {
        for (final e in raw.entries)
          if (int.tryParse(e.key) != null)
            int.parse(e.key): JsonHelper.toInt(e.value) ?? 0,
      },
    );
  }
}

/// GET `shop('/items/{itemId}/reviews')` (CustomerReviewController.ItemReviewsDto).
class ItemReviewsModel {
  final ReviewSummaryModel summary;
  final IPage<ReviewModel> reviews;
  const ItemReviewsModel({
    this.summary = const ReviewSummaryModel(),
    this.reviews = const IPage(),
  });

  factory ItemReviewsModel.fromJson(Map<String, dynamic> json) {
    final summary = JsonHelper.toMap(json['summary']);
    return ItemReviewsModel(
      summary: summary == null
          ? const ReviewSummaryModel()
          : ReviewSummaryModel.fromJson(summary),
      reviews: ReviewModel.pageFromJson(json['reviews']),
    );
  }
}

/// POST `shop('/reviews')` (ReviewDtos.WriteForm).
class ReviewWriteBody {
  final String orderNo;
  final String itemId;
  final int rating;
  final String content;
  const ReviewWriteBody({
    required this.orderNo,
    required this.itemId,
    required this.rating,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
    'orderNo': orderNo,
    'itemId': JsonHelper.idToJson(itemId),
    'rating': rating,
    'content': content.trim(),
  };
}
