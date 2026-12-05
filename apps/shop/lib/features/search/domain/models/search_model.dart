import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';

/// `SearchResultDto`: {query, effectiveQuery (the query actually searched), items (store shelf page)}.
class SearchResultModel {
  final String? query;
  final String? effectiveQuery;
  final IPage<ItemModel> items;

  const SearchResultModel({
    this.query,
    this.effectiveQuery,
    this.items = const IPage(),
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) =>
      SearchResultModel(
        query: json['query']?.toString(),
        effectiveQuery: json['effectiveQuery']?.toString(),
        items: ItemModel.pageFromJson(json['items']),
      );
}

class PopularKeywordModel {
  final int? rank;
  final String? keyword;
  final bool pinned;

  const PopularKeywordModel({this.rank, this.keyword, this.pinned = false});

  factory PopularKeywordModel.fromJson(Map<String, dynamic> json) =>
      PopularKeywordModel(
        rank: (json['rank'] as num?)?.toInt(),
        keyword: json['keyword']?.toString(),
        pinned: json['pinned'] == true,
      );

  /// `PublicPopularDto` {computedAt, keywords}: the keywords that have text.
  static List<PopularKeywordModel> listFromJson(Object? raw) {
    final list = raw is Map<String, dynamic> ? raw['keywords'] : null;
    return list is List
        ? list
              .whereType<Map<String, dynamic>>()
              .map(PopularKeywordModel.fromJson)
              .where((k) => k.keyword?.trim().isNotEmpty == true)
              .toList()
        : const [];
  }
}
