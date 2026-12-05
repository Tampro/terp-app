import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';
import 'package:homeplus_express/features/search/domain/repositories/search_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchRepository implements SearchRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  SearchRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<ApiResult<SearchResultModel>> search(
    String storeId,
    String query,
    int page,
  ) => apiClient.getData(
    AppConstants.storeSearch(storeId),
    query: {'q': query, 'page': page, 'size': AppConstants.pageSize},
    auth: false,
    parse: (d) => d is Map<String, dynamic>
        ? SearchResultModel.fromJson(d)
        : const SearchResultModel(),
  );

  @override
  Future<ApiResult<List<PopularKeywordModel>>> getPopularKeywords() =>
      apiClient.getData(
        AppConstants.popularKeywords,
        auth: false,
        parse: PopularKeywordModel.listFromJson,
      );

  @override
  List<String> getRecentSearches() =>
      sharedPreferences.getStringList(AppConstants.recentSearchesKey) ??
      const [];

  @override
  Future<void> saveRecentSearches(List<String> queries) =>
      sharedPreferences.setStringList(AppConstants.recentSearchesKey, queries);
}
