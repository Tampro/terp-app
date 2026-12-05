import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';

abstract class SearchServiceInterface {
  /// Trimmed, inner spaces collapsed, at most [maxLength] characters; empty = nothing to search.
  String normalize(String text);
  Future<ApiResult<SearchResultModel>> search(
    String storeId,
    String query,
    int page,
  );
  Future<ApiResult<List<PopularKeywordModel>>> getPopularKeywords();
  List<String> getRecentSearches();
  Future<List<String>> addRecentSearch(String query);
  Future<List<String>> removeRecentSearch(String query);
  Future<void> clearRecentSearches();
}
