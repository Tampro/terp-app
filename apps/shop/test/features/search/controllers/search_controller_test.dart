import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/search/controllers/search_controller.dart';
import 'package:homeplus_express/features/search/domain/services/search_service.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';
import 'package:homeplus_express/helper/debouncer.dart';

import '../domain/services/search_service_test.dart';

class _StoreService implements StoreServiceInterface {
  SelectedStoreModel? store;
  _StoreService(this.store);
  @override
  SelectedStoreModel? getSelectedStore() => store;
  @override
  Future<void> saveSelectedStore(SelectedStoreModel? s) async => store = s;
  @override
  Future<StoreResolveOutcome> resolveFromLocation() async =>
      const StoreResolveOutcome(StoreResolveStatus.noServing);
  @override
  Future<ApiResult<ShopStatusModel>> getStatus({String? storeId}) async =>
      const ApiResult(statusCode: 200, data: ShopStatusModel());
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 80));

void main() {
  late FakeSearchRepo repo;
  late StoreController store;
  late ShopSearchController controller;

  setUp(() {
    Get.testMode = true;
    repo = FakeSearchRepo();
    store = StoreController(
      storeService: _StoreService(const SelectedStoreModel(id: 's1')),
    );
    controller = ShopSearchController(
      searchService: SearchService(searchRepository: repo),
      storeController: store,
      debouncer: Debouncer(delay: const Duration(milliseconds: 30)),
    )..onInit();
  });

  tearDown(() => controller.onClose());

  test('typing searches once, after the pause, with the last text', () async {
    controller.onTextChanged('m');
    controller.onTextChanged('mi');
    controller.onTextChanged('  mlik ');
    expect(repo.calls, isEmpty);
    await _settle();
    expect(repo.calls, [('s1', 'mlik', 0)]);
    expect(controller.correctedQuery, 'milk');
    expect(controller.results.items!.map((i) => i.itemId), ['mlik-0']);
    expect(repo.recent, isEmpty, reason: 'typing is not remembered');
  });

  test('pages append until last; submit is remembered', () async {
    await controller.submit('우유');
    expect(repo.recent, ['우유']);
    await controller.results.loadMore();
    await controller.results.loadMore(); // last page: no third call
    expect(repo.calls.map((c) => c.$3), [0, 1]);
    expect(controller.results.items, hasLength(2));
    expect(controller.results.last, isTrue);
  });

  test('submit cancels a pending debounced search', () async {
    controller.onTextChanged('a');
    await controller.submit('b');
    await _settle();
    expect(repo.calls.map((c) => c.$2), ['b']);
  });

  test('a store change searches again; no store clears', () async {
    await controller.submit('x');
    await store.selectStore(const SelectedStoreModel(id: 's2'));
    await _settle();
    expect(repo.calls.last, ('s2', 'x', 0));
    await store.selectStore(null);
    await _settle();
    expect(controller.results.items, isNull);
    expect(repo.calls, hasLength(2));
  });

  test('empty query clears results without a call', () async {
    controller.clearQuery();
    expect(controller.results.items, isNull);
    expect(repo.calls, isEmpty);
    expect(const ApiResult<void>(statusCode: 200).isSuccess, isTrue);
  });
}
