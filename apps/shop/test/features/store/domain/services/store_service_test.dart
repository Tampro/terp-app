import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';
import 'package:homeplus_express/features/store/domain/services/store_service.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';

class _Repo implements StoreRepositoryInterface {
  ApiResult<ResolveModel> answer;
  SelectedStoreModel? saved;
  (double, double)? asked;
  _Repo(this.answer);

  @override
  Future<ApiResult<ResolveModel>> resolve(double lat, double lon) async {
    asked = (lat, lon);
    return answer;
  }

  @override
  SelectedStoreModel? getSelectedStore() => saved;
  @override
  Future<void> saveSelectedStore(SelectedStoreModel? store) async =>
      saved = store;
}

class _Location implements LocationProviderInterface {
  final PositionResult position;
  const _Location(this.position);
  @override
  Future<PositionResult> currentPosition() async => position;
}

StoreService _service(_Repo repo, PositionResult p) =>
    StoreService(storeRepository: repo, locationProvider: _Location(p));

void main() {
  const here = PositionResult(37.48, 126.89);

  test(
    'resolve DTO → selected store (closed store still selectable)',
    () async {
      final repo = _Repo(
        ApiResult(
          statusCode: 200,
          data: ResolveModel.fromJson({
            'store': {'id': '42', 'code': 'GN', 'name': '강남점', 'lat': 37.4},
            'orderableNow': false,
            'opensAt': '2026-12-06T00:00:00Z',
          }),
        ),
      );
      final out = await _service(repo, here).resolveFromLocation();
      expect(out.status, StoreResolveStatus.selected);
      expect(out.store!.id, '42');
      expect(out.store!.name, '강남점');
      expect(out.store!.orderableNow, isFalse);
      expect(out.store!.opensAt, '2026-12-06T00:00:00Z');
      expect(repo.asked, (37.48, 126.89));
    },
  );

  test('STO_010 means no store delivers here', () async {
    final repo = _Repo(
      const ApiResult(statusCode: 404, result: false, code: 'STO_010'),
    );
    final out = await _service(repo, here).resolveFromLocation();
    expect(out.status, StoreResolveStatus.noServing);
  });

  test('success without a store id is also "no store"', () async {
    final repo = _Repo(
      ApiResult(statusCode: 200, data: ResolveModel.fromJson(const {})),
    );
    final out = await _service(repo, here).resolveFromLocation();
    expect(out.status, StoreResolveStatus.noServing);
  });

  test('other failures carry the result', () async {
    final repo = _Repo(const ApiResult.network());
    final out = await _service(repo, here).resolveFromLocation();
    expect(out.status, StoreResolveStatus.error);
    expect(out.error!.isNetworkError, isTrue);
  });

  test('denied permission / no fix never call the backend', () async {
    final repo = _Repo(const ApiResult(statusCode: 200));
    expect(
      (await _service(
        repo,
        const PositionResult.denied(),
      ).resolveFromLocation()).status,
      StoreResolveStatus.denied,
    );
    expect(
      (await _service(
        repo,
        const PositionResult.unavailable(),
      ).resolveFromLocation()).status,
      StoreResolveStatus.locationFailed,
    );
    expect(repo.asked, isNull);
  });

  test('selected store survives a JSON round trip; bad data is ignored', () {
    const store = SelectedStoreModel(
      id: '42',
      name: '강남점',
      orderableNow: false,
    );
    final back = SelectedStoreModel.fromJson(store.toJson())!;
    expect(back.id, '42');
    expect(back.orderableNow, isFalse);
    expect(back.source, 'location');
    expect(SelectedStoreModel.fromJson({'name': 'x'}), isNull);
    expect(SelectedStoreModel.fromJson('x'), isNull);
    expect(const SelectedStoreModel(id: '9').displayName, '9');
  });
}
