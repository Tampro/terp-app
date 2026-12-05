import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';

abstract class CouponRepositoryInterface {
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
    int size,
  );
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(
    int page,
    int size,
  );
  Future<ApiResult<WalletEntryModel>> claim(String couponId);
  Future<ApiResult<WalletEntryModel>> redeem(String code);
}
