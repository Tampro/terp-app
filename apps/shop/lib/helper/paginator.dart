import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/util/material.dart';

typedef PageFetcher<T> = Future<ApiResult<IPage<T>>> Function(int page);

/// Zero-based paging state of one list: first page on [refresh], next on [loadMore]. A refresh drops any page still in
/// flight from an older query (generation counter), so a slow old answer never overwrites a newer list.
class Paginator<T> extends ChangeNotifier {
  PageFetcher<T> _fetch;
  Paginator(this._fetch);

  /// null until the first page arrived.
  List<T>? items;
  int _page = -1;
  bool last = false;
  bool isLoading = false;
  ApiResult<dynamic>? error;
  int _generation = 0;
  bool _disposed = false;

  /// Replace the fetcher (new store / query) and start again.
  Future<void> reset(PageFetcher<T> fetch) {
    _fetch = fetch;
    return refresh();
  }

  /// Clear without loading (no store, empty query).
  void clear() {
    _generation++;
    items = null;
    _page = -1;
    last = false;
    isLoading = false;
    error = null;
    _notify();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    isLoading = true;
    error = null;
    _notify();
    await _load(0, generation, replace: true);
  }

  Future<void> loadMore() async {
    if (isLoading || last || items == null) return;
    final generation = _generation;
    isLoading = true;
    _notify();
    await _load(_page + 1, generation, replace: false);
  }

  Future<void> _load(int page, int generation, {required bool replace}) async {
    final result = await _fetch(page);
    if (generation != _generation || _disposed) return;
    if (result.isSuccess) {
      final data = result.data ?? IPage<T>(page: page);
      items = replace ? [...data.content] : [...?items, ...data.content];
      _page = page;
      // An empty page also ends the list, whatever `last` says.
      last = data.last || data.content.isEmpty;
      error = null;
    } else {
      error = result;
      if (replace) items = null;
    }
    isLoading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
