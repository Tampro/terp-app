import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/controllers/coupon_controller.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service_interface.dart';

class _Service implements CouponServiceInterface {
  final List<(WalletView, int)> calls = [];

  @override
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
  ) async {
    calls.add((view, page));
    return ApiResult(
      statusCode: 200,
      data: IPage(
        content: [WalletEntryModel(id: '${view.name}-$page')],
        page: page,
        last: page >= 1,
      ),
    );
  }

  @override
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(int page) async =>
      const ApiResult(statusCode: 200, data: IPage());
  @override
  Future<ApiResult<WalletEntryModel>> claim(String couponId) async =>
      const ApiResult(statusCode: 200);
  @override
  Future<ApiResult<WalletEntryModel>> redeem(String code) async =>
      const ApiResult(statusCode: 200);
}

void main() {
  test(
    'each tab has its own paged list, loaded once when first shown',
    () async {
      final service = _Service();
      final c = CouponController(couponService: service);

      await c.openTab(WalletView.usable);
      await c.openTab(WalletView.usable);
      expect(service.calls, [(WalletView.usable, 0)]);

      await c.wallet[WalletView.usable]!.loadMore();
      expect(c.wallet[WalletView.usable]!.items!.map((e) => e.id), [
        'usable-0',
        'usable-1',
      ]);
      expect(c.wallet[WalletView.usable]!.last, isTrue);

      await c.openTab(WalletView.expired);
      expect(service.calls.last, (WalletView.expired, 0));
      expect(c.wallet[WalletView.used]!.items, isNull);
      expect(c.wallet[WalletView.expired]!.items!.single.id, 'expired-0');

      await c.openTab(WalletView.usable, refresh: true);
      expect(service.calls.last, (WalletView.usable, 0));
      expect(c.wallet[WalletView.usable]!.items, hasLength(1));
      c.onClose();
    },
  );

  test('claimed state: from the list or claimed in this session', () {
    final c = CouponController(couponService: _Service());
    const listed = ClaimableCouponModel(
      coupon: CouponSnapshotModel(id: '4'),
      claimed: true,
    );
    const fresh = ClaimableCouponModel(coupon: CouponSnapshotModel(id: '5'));
    expect(c.isClaimed(listed), isTrue);
    expect(c.isClaimed(fresh), isFalse);
    c.claimedIds.add('5');
    expect(c.isClaimed(fresh), isTrue);
    c.onClose();
  });
}
