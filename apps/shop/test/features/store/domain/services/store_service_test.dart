import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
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

  ApiResult<ShopStatusModel> status = const ApiResult(
    statusCode: 200,
    data: ShopStatusModel(),
  );
  String? statusAsked;

  @override
  Future<ApiResult<ShopStatusModel>> getStatus({String? storeId}) async {
    statusAsked = storeId;
    return status;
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

  group('shop status (AP-07 / G-07)', () {
    // ShopStatusService.StatusDto as served by GET /public/shop/{slug}/status?storeId=7
    const fixture = {
      'maintenance': {
        'enabled': true,
        'active': true,
        'scheduled': false,
        'message': '02:00-04:00 점검',
        'startsAt': '2026-12-06T17:00:00Z',
        'endsAt': '2026-12-06T19:00:00Z',
      },
      'store': {
        'storeId': '7',
        'orderableNow': false,
        'opensAt': null,
        'pause': {
          'paused': true,
          'reason': 'WEATHER',
          'message': '폭설로 잠시 쉽니다',
          'pausedAt': '2026-12-05T01:00:00Z',
          'resumeAt': '2026-12-05T05:00:00Z',
        },
      },
    };

    test('StatusDto parses maintenance, store and pause', () {
      final s = ShopStatusModel.fromJson(fixture);
      expect(s.maintenance.active, isTrue);
      expect(s.maintenance.message, '02:00-04:00 점검');
      expect(s.maintenance.endsAt, '2026-12-06T19:00:00Z');
      expect(s.store!.storeId, '7');
      expect(s.store!.orderableNow, isFalse);
      expect(s.store!.pause!.reason, 'WEATHER');
      expect(s.store!.pause!.resumeAt, '2026-12-05T05:00:00Z');
      final none = ShopStatusModel.fromJson({
        'maintenance': {'enabled': false, 'active': false, 'scheduled': false},
        'store': null,
      });
      expect(none.maintenance.active, isFalse);
      expect(none.store, isNull);
    });

    test('resolve gains the pause', () {
      final r = ResolveModel.fromJson({
        'store': {'id': '7', 'name': '서초점'},
        'orderableNow': false,
        'opensAt': null,
        'pause': {'paused': true, 'reason': 'OTHER', 'message': null},
      });
      expect(r.pause!.paused, isTrue);
      expect(ResolveModel.fromJson({'store': null}).pause, isNull);
    });

    test('maintenance: active → screen, scheduled → banner only', () {
      const active = MaintenanceModel(enabled: true, active: true);
      const scheduled = MaintenanceModel(
        enabled: true,
        scheduled: true,
        startsAt: '2026-12-06T17:00:00Z',
      );
      expect(StoreService.showMaintenanceScreen(active), isTrue);
      expect(StoreService.showMaintenanceNotice(active), isFalse);
      expect(StoreService.showMaintenanceScreen(scheduled), isFalse);
      expect(StoreService.showMaintenanceNotice(scheduled), isTrue);
      expect(StoreService.showMaintenanceScreen(MaintenanceModel.off), isFalse);
      expect(StoreService.showMaintenanceNotice(MaintenanceModel.off), isFalse);
      expect(StoreService.showMaintenanceScreen(null), isFalse);
    });

    test('pause applies only to the selected store while paused', () {
      final status = ShopStatusModel.fromJson(fixture).store;
      expect(StoreService.activePause(status, '7')?.reason, 'WEATHER');
      expect(StoreService.activePause(status, '8'), isNull);
      expect(StoreService.activePause(status, null), isNull);
      expect(
        StoreService.activePause(
          const StoreStatusModel(storeId: '7', pause: PauseModel()),
          '7',
        ),
        isNull,
      );
      expect(
        StoreService.ordersBlocked(MaintenanceModel.off, status, '7'),
        isTrue,
      );
      expect(
        StoreService.ordersBlocked(MaintenanceModel.off, status, '8'),
        isFalse,
      );
      expect(
        StoreService.ordersBlocked(
          const MaintenanceModel(enabled: true, active: true),
          null,
          null,
        ),
        isTrue,
      );
    });

    test('pause reason labels; unknown → other', () {
      expect(
        PauseReason.labelKey('STAFF_SHORTAGE'),
        'store_pause_reason_staff_shortage',
      );
      expect(PauseReason.labelKey('NEW_CODE'), 'store_pause_reason_other');
      expect(PauseReason.labelKey(null), isNull);
    });

    test('getStatus passes the store id', () async {
      final repo = _Repo(const ApiResult(statusCode: 200));
      await _service(repo, here).getStatus(storeId: '7');
      expect(repo.statusAsked, '7');
    });
  });
}
