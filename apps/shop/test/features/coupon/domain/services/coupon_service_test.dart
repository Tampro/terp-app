import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/domain/repositories/coupon_repository_interface.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service.dart';

class _Repo implements CouponRepositoryInterface {
  final List<(WalletView, int, int)> walletCalls = [];
  int? claimableSize;
  String? redeemed;

  @override
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
    int size,
  ) async {
    walletCalls.add((view, page, size));
    return const ApiResult(statusCode: 200, data: IPage());
  }

  @override
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(
    int page,
    int size,
  ) async {
    claimableSize = size;
    return const ApiResult(statusCode: 200, data: IPage());
  }

  @override
  Future<ApiResult<WalletEntryModel>> claim(String couponId) async =>
      const ApiResult(statusCode: 200, data: WalletEntryModel());

  @override
  Future<ApiResult<WalletEntryModel>> redeem(String code) async {
    redeemed = code;
    return const ApiResult(statusCode: 200, data: WalletEntryModel());
  }
}

void main() {
  test('page size is at most 100', () async {
    final repo = _Repo();
    final service = CouponService(couponRepository: repo, pageSize: 500);
    expect(service.pageSize, 100);
    await service.getMyCoupons(WalletView.used, 2);
    expect(repo.walletCalls.single, (WalletView.used, 2, 100));
    await service.getClaimable(0);
    expect(repo.claimableSize, 100);
    expect(CouponService(couponRepository: repo).pageSize, 20);
  });

  test('redeem trims; blank or over 32 characters is not sent', () async {
    final repo = _Repo();
    final service = CouponService(couponRepository: repo);
    await service.redeem('  abcd-efgh-jkmn ');
    expect(repo.redeemed, 'abcd-efgh-jkmn');

    repo.redeemed = null;
    final blank = await service.redeem('   ');
    expect(blank.isSuccess, isFalse);
    expect(repo.redeemed, isNull);
    final long = await service.redeem('A' * 33);
    expect(long.isSuccess, isFalse);
    expect(repo.redeemed, isNull);
  });
}
