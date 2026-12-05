import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/search/domain/models/search_model.dart';
import 'package:homeplus_express/features/search/domain/services/search_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/helper/debouncer.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-06 search at the selected store: typing searches after a pause (debounced), submit / keyword tap searches at once
/// and is remembered on the device. Results are paged by 20 and restart when the store changes.
class ShopSearchController extends GetxController {
  final SearchServiceInterface searchService;
  final StoreController storeController;
  final Debouncer debouncer;

  ShopSearchController({
    required this.searchService,
    required this.storeController,
    Debouncer? debouncer,
  }) : debouncer = debouncer ?? Debouncer(),
       recentSearches = searchService.getRecentSearches();

  late final Paginator<ItemModel> results = Paginator(_fetch);
  List<PopularKeywordModel> popularKeywords = const [];
  List<String> recentSearches;

  /// The query of the shown results ('' = nothing searched).
  String query = '';

  /// Set when the backend corrected the query (typo / synonym).
  String? correctedQuery;

  void Function()? _removeStoreListener;
  String? _storeId;

  @override
  void onInit() {
    super.onInit();
    _storeId = storeController.storeId;
    _removeStoreListener = storeController.addListener(() {
      if (storeController.storeId == _storeId) return;
      _storeId = storeController.storeId;
      _search(query);
    });
    getPopularKeywords();
  }

  Future<void> getPopularKeywords() async {
    final result = await searchService.getPopularKeywords();
    if (result.isSuccess) {
      popularKeywords = result.data ?? const [];
      update();
    }
  }

  /// Each keystroke: searches when the typing pauses.
  void onTextChanged(String text) {
    debouncer.run(() => _search(searchService.normalize(text)));
  }

  /// Submit or keyword / recent tap: searches now and remembers the query.
  Future<void> submit(String text) async {
    debouncer.cancel();
    final q = searchService.normalize(text);
    if (q.isNotEmpty) {
      recentSearches = await searchService.addRecentSearch(q);
    }
    await _search(q);
  }

  void clearQuery() {
    debouncer.cancel();
    _search('');
  }

  Future<void> removeRecentSearch(String q) async {
    recentSearches = await searchService.removeRecentSearch(q);
    update();
  }

  Future<void> clearRecentSearches() async {
    recentSearches = const [];
    update();
    await searchService.clearRecentSearches();
  }

  Future<void> _search(String q) async {
    query = q;
    correctedQuery = null;
    update();
    if (q.isEmpty || storeController.storeId == null) {
      results.clear();
      return;
    }
    await results.refresh();
  }

  Future<ApiResult<IPage<ItemModel>>> _fetch(int page) async {
    final storeId = storeController.storeId;
    final q = query;
    if (storeId == null || q.isEmpty) {
      return const ApiResult(statusCode: 200, data: IPage());
    }
    final result = await searchService.search(storeId, q, page);
    final data = result.data;
    if (page == 0 && result.isSuccess && q == query) {
      final effective = data?.effectiveQuery;
      correctedQuery =
          effective != null &&
              effective.isNotEmpty &&
              effective.toLowerCase() != q.toLowerCase()
          ? effective
          : null;
      update();
    }
    return ApiResult(
      statusCode: result.statusCode,
      result: result.result,
      code: result.code,
      message: result.message,
      errors: result.errors,
      data: data?.items,
    );
  }

  @override
  void onClose() {
    debouncer.cancel();
    _removeStoreListener?.call();
    results.dispose();
    super.onClose();
  }
}
