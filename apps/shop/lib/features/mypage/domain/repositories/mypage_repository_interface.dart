import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';

abstract class MyPageRepositoryInterface {
  Future<ApiResult<IPage<WishModel>>> getWishlist({
    String? storeId,
    required int page,
    required int size,
  });
  Future<ApiResult<WishModel>> addWish(String itemId, String storeId);
  Future<ApiResult<void>> removeWish(String itemId);

  Future<ApiResult<IPage<FrequentItemModel>>> getFrequentItems(
    String? storeId,
    int page,
    int size,
  );

  Future<ApiResult<RestockAlertModel>> subscribeRestock(
    String itemId,
    String storeId,
  );
  Future<ApiResult<IPage<RestockAlertModel>>> getRestockAlerts(
    RestockStatus? status,
    int page,
    int size,
  );
  Future<ApiResult<void>> cancelRestock(String id);

  Future<ApiResult<ReferralModel>> getReferral();
  Future<ApiResult<ReferralModel>> applyReferral(String code);

  Future<ApiResult<ReceiptModel>> getReceipt(String orderNo);
  Future<ApiResult<List<PrivacyEventModel>>> getPrivacyHistory();
}
