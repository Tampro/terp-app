import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';
import 'package:homeplus_express/features/search/domain/repositories/search_repository_interface.dart';
import 'package:homeplus_express/features/search/domain/services/search_service_interface.dart';

class SearchService implements SearchServiceInterface {
  /// The backend accepts 1–50 characters after normalising (STO_027).
  static const int maxLength = 50;
  static const int recentMax = 10;
  static final RegExp _spaces = RegExp(r'\s+');

  final SearchRepositoryInterface searchRepository;
  SearchService({required this.searchRepository});

  @override
  String normalize(String text) {
    final q = text.trim().replaceAll(_spaces, ' ');
    return q.length > maxLength ? q.substring(0, maxLength).trim() : q;
  }

  @override
  Future<ApiResult<SearchResultModel>> search(
    String storeId,
    String query,
    int page,
  ) => searchRepository.search(storeId, query, page);

  @override
  Future<ApiResult<List<PopularKeywordModel>>> getPopularKeywords() =>
      searchRepository.getPopularKeywords();

  @override
  List<String> getRecentSearches() => searchRepository.getRecentSearches();

  /// Newest first, case-insensitive duplicates dropped, at most [recentMax].
  @override
  Future<List<String>> addRecentSearch(String query) async {
    final q = normalize(query);
    final current = searchRepository.getRecentSearches();
    if (q.isEmpty) return current;
    final next = [
      q,
      ...current.where((x) => x.toLowerCase() != q.toLowerCase()),
    ].take(recentMax).toList();
    await searchRepository.saveRecentSearches(next);
    return next;
  }

  @override
  Future<List<String>> removeRecentSearch(String query) async {
    final next = searchRepository
        .getRecentSearches()
        .where((x) => x != query)
        .toList();
    await searchRepository.saveRecentSearches(next);
    return next;
  }

  @override
  Future<void> clearRecentSearches() =>
      searchRepository.saveRecentSearches(const []);
}
