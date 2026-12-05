import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/domain/repositories/coupon_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class CouponRepository implements CouponRepositoryInterface {
  final ApiClient apiClient;
  CouponRepository({required this.apiClient});

  static WalletEntryModel _entry(dynamic d) => d is Map<String, dynamic>
      ? WalletEntryModel.fromJson(d)
      : const WalletEntryModel();

  @override
  Future<ApiResult<IPage<WalletEntryModel>>> getMyCoupons(
    WalletView view,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.myCoupons,
    query: {'status': view.apiValue, 'page': page, 'size': size},
    parse: WalletEntryModel.pageFromJson,
  );

  @override
  Future<ApiResult<IPage<ClaimableCouponModel>>> getClaimable(
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.claimableCoupons,
    query: {'page': page, 'size': size},
    parse: ClaimableCouponModel.pageFromJson,
  );

  @override
  Future<ApiResult<WalletEntryModel>> claim(String couponId) => apiClient
      .postData(AppConstants.claimCoupon(couponId), null, parse: _entry);

  @override
  Future<ApiResult<WalletEntryModel>> redeem(String code) => apiClient.postData(
    AppConstants.redeemCoupon,
    {'code': code},
    parse: _entry,
  );
}
