import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';

abstract class MyPageServiceInterface {
  // Wishlist
  Future<ApiResult<IPage<WishModel>>> getWishlist(String storeId, int page);

  /// Every wished item id (all pages, no shelf data), for the hearts on cards.
  Future<ApiResult<Set<String>>> getWishedIds();
  Future<ApiResult<void>> setWished(String itemId, String storeId, bool wish);

  /// [ids] after toggling [itemId] (a new set; the input is not changed).
  Set<String> toggled(Set<String> ids, String itemId);

  /// [ids] with only [itemId] put back as before a failed change to [wish] (other hearts may have changed meanwhile).
  Set<String> rolledBack(Set<String> ids, String itemId, {required bool wish});

  // Frequently bought
  Future<ApiResult<IPage<FrequentItemModel>>> getFrequentItems(
    String storeId,
    int page,
  );

  // Restock alerts
  Future<ApiResult<RestockAlertModel>> subscribeRestock(
    String itemId,
    String storeId,
  );
  Future<ApiResult<IPage<RestockAlertModel>>> getRestockAlerts(
    RestockStatus status,
    int page,
  );

  /// Every WAITING alert (all pages), to show "cancel" on a sold-out item.
  Future<ApiResult<List<RestockAlertModel>>> getWaitingAlerts();
  Future<ApiResult<void>> cancelRestock(String id);

  /// The WAITING alert of [itemId] at [storeId] in [waiting], if any.
  RestockAlertModel? waitingFor(
    List<RestockAlertModel> waiting,
    String itemId,
    String storeId,
  );

  // Referral
  Future<ApiResult<ReferralModel>> getReferral();

  /// A friend's code can be applied only once, while [ReferralModel.codeApplied] is false.
  bool canApplyCode(ReferralModel? referral);

  /// Trimmed, upper-case code as the backend compares it.
  String normalizeCode(String raw);

  /// Translation key of a client-side problem with [raw], or null when it can be sent.
  String? validateCode(String raw, ReferralModel? referral);
  Future<ApiResult<ReferralModel>> applyReferral(String raw);

  // Receipt / privacy
  Future<ApiResult<ReceiptModel>> getReceipt(String orderNo);

  /// The totals block of [receipt]: zero discounts / fees / adjustments are left out, discounts are negative.
  List<ReceiptRow> receiptRows(ReceiptModel receipt);
  Future<ApiResult<List<PrivacyEventModel>>> getPrivacyHistory();
}
