import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/domain/repositories/coupon_repository_interface.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class CouponService implements CouponServiceInterface {
  /// RedeemForm @Size(max = 32).
  static const int codeMax = 32;

  final CouponRepositoryInterface couponRepository;
  final int pageSize;
  CouponService({
    required this.couponRepository,
    int pageSize = AppConstants.walletPageSize,
  }) : pageSize = clampPageSize(pageSize);

  /// The wallet endpoints refuse pages over 100.
  static int clampPageSize(int size) =>
      size.clamp(1, AppConstants.walletMaxPageSize);

  static String? normalizeCode(String code) {
    final c = code.trim();
    return c.isEmpty || c.length > codeMax ? null : c;
  }

  @override
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
  ) => couponRepository.getMyCoupons(view, page, pageSize);

  @override
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(int page) =>
      couponRepository.getClaimable(page, pageSize);

  @override
  Future<ApiResult<WalletEntryModel>> claim(String couponId) =>
      couponRepository.claim(couponId);

  @override
  Future<ApiResult<WalletEntryModel>> redeem(String code) async {
    final c = normalizeCode(code);
    if (c == null) {
      return const ApiResult(
        statusCode: 400,
        result: false,
        code: 'COMMON_001',
      );
    }
    return couponRepository.redeem(c);
  }
}
