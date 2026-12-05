import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';

abstract class SearchRepositoryInterface {
  Future<ApiResult<SearchResultModel>> search(
    String storeId,
    String query,
    int page,
  );
  Future<ApiResult<List<PopularKeywordModel>>> getPopularKeywords();
  List<String> getRecentSearches();
  Future<void> saveRecentSearches(List<String> queries);
}
