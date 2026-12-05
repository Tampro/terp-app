import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';

abstract class CouponServiceInterface {
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
  );
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(int page);
  Future<ApiResult<WalletEntryModel>> claim(String couponId);

  /// [code] as typed (the backend ignores case, spaces and dashes); blank or over 32 characters is not sent.
  Future<ApiResult<WalletEntryModel>> redeem(String code);
}
