import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';
import 'package:homeplus_express/features/search/domain/repositories/search_repository_interface.dart';
import 'package:homeplus_express/features/search/domain/services/search_service.dart';

class FakeSearchRepo implements SearchRepositoryInterface {
  List<String> recent = [];
  final calls = <(String, String, int)>[];
  int totalPages = 2;

  @override
  Future<ApiResult<SearchResultModel>> search(
    String storeId,
    String query,
    int page,
  ) async {
    calls.add((storeId, query, page));
    return ApiResult(
      statusCode: 200,
      data: SearchResultModel.fromJson({
        'query': query,
        'effectiveQuery': query == 'mlik' ? 'milk' : query,
        'items': {
          'content': [
            {'itemId': '$query-$page'},
          ],
          'page': page,
          'last': page >= totalPages - 1,
        },
      }),
    );
  }

  @override
  Future<ApiResult<List<PopularKeywordModel>>> getPopularKeywords() async =>
      ApiResult(
        statusCode: 200,
        data: PopularKeywordModel.listFromJson({
          'computedAt': null,
          'keywords': [
            {'rank': 1, 'keyword': '우유', 'pinned': true},
            {'rank': 2, 'keyword': ' '},
          ],
        }),
      );

  @override
  List<String> getRecentSearches() => recent;
  @override
  Future<void> saveRecentSearches(List<String> queries) async =>
      recent = queries;
}

void main() {
  test('normalize trims, collapses spaces and caps at 50', () {
    final s = SearchService(searchRepository: FakeSearchRepo());
    expect(s.normalize('  우유   1L '), '우유 1L');
    expect(s.normalize('a' * 80).length, SearchService.maxLength);
    expect(s.normalize('   '), '');
  });

  test(
    'recent searches: newest first, case-insensitive dedupe, max 10',
    () async {
      final repo = FakeSearchRepo();
      final s = SearchService(searchRepository: repo);
      for (var i = 0; i < 12; i++) {
        await s.addRecentSearch('q$i');
      }
      expect(repo.recent, hasLength(SearchService.recentMax));
      expect(repo.recent.first, 'q11');
      await s.addRecentSearch('Q5');
      expect(repo.recent.first, 'Q5');
      expect(repo.recent.where((x) => x.toLowerCase() == 'q5'), hasLength(1));
      await s.removeRecentSearch('Q5');
      expect(repo.recent.contains('Q5'), isFalse);
      await s.addRecentSearch('  ');
      expect(repo.recent.first, isNot(''));
    },
  );

  test(
    'popular keywords skip blank words; result models tolerate nulls',
    () async {
      final s = SearchService(searchRepository: FakeSearchRepo());
      final popular = (await s.getPopularKeywords()).data!;
      expect(popular.map((k) => k.keyword), ['우유']);
      expect(popular.first.pinned, isTrue);
      expect(PopularKeywordModel.listFromJson(null), isEmpty);
      final empty = SearchResultModel.fromJson(const {'items': null});
      expect(empty.items.content, isEmpty);
      expect(empty.effectiveQuery, isNull);
    },
  );
}
