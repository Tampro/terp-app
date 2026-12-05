import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/repositories/mypage_repository_interface.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';

class MyPageRepository implements MyPageRepositoryInterface {
  final ApiClient apiClient;
  MyPageRepository({required this.apiClient});

  static Map<String, dynamic> _itemAtStore(String itemId, String storeId) => {
    'itemId': JsonHelper.idToJson(itemId),
    'storeId': JsonHelper.idToJson(storeId),
  };

  static ReferralModel _referral(dynamic d) => d is Map<String, dynamic>
      ? ReferralModel.fromJson(d)
      : const ReferralModel();

  @override
  Future<ApiResult<IPage<WishModel>>> getWishlist({
    String? storeId,
    required int page,
    required int size,
  }) => apiClient.getData(
    AppConstants.wishlist,
    query: {'storeId': ?storeId, 'page': page, 'size': size},
    parse: WishModel.pageFromJson,
  );

  @override
  Future<ApiResult<WishModel>> addWish(String itemId, String storeId) =>
      apiClient.postData(
        AppConstants.wishlist,
        _itemAtStore(itemId, storeId),
        parse: (d) => d is Map<String, dynamic>
            ? WishModel.fromJson(d)
            : const WishModel(),
      );

  @override
  Future<ApiResult<void>> removeWish(String itemId) =>
      apiClient.deleteData(AppConstants.wish(itemId));

  @override
  Future<ApiResult<IPage<FrequentItemModel>>> getFrequentItems(
    String? storeId,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.frequentItems,
    query: {'storeId': ?storeId, 'page': page, 'size': size},
    parse: FrequentItemModel.pageFromJson,
  );

  @override
  Future<ApiResult<RestockAlertModel>> subscribeRestock(
    String itemId,
    String storeId,
  ) => apiClient.postData(
    AppConstants.restockAlerts,
    _itemAtStore(itemId, storeId),
    parse: (d) => d is Map<String, dynamic>
        ? RestockAlertModel.fromJson(d)
        : const RestockAlertModel(),
  );

  @override
  Future<ApiResult<IPage<RestockAlertModel>>> getRestockAlerts(
    RestockStatus? status,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.restockAlerts,
    query: {'status': ?status?.apiValue, 'page': page, 'size': size},
    parse: RestockAlertModel.pageFromJson,
  );

  @override
  Future<ApiResult<void>> cancelRestock(String id) =>
      apiClient.deleteData(AppConstants.restockAlert(id));

  @override
  Future<ApiResult<ReferralModel>> getReferral() =>
      apiClient.getData(AppConstants.referral, parse: _referral);

  @override
  Future<ApiResult<ReferralModel>> applyReferral(String code) => apiClient
      .postData(AppConstants.referralApply, {'code': code}, parse: _referral);

  @override
  Future<ApiResult<ReceiptModel>> getReceipt(String orderNo) =>
      apiClient.getData(
        AppConstants.orderReceipt(orderNo),
        parse: (d) => d is Map<String, dynamic>
            ? ReceiptModel.fromJson(d)
            : const ReceiptModel(),
      );

  @override
  Future<ApiResult<List<PrivacyEventModel>>> getPrivacyHistory() =>
      apiClient.getData(
        AppConstants.privacyHistory,
        parse: PrivacyEventModel.listFromJson,
      );
}
