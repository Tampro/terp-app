import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/repositories/mypage_repository_interface.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// P9 my page: wishlist, frequently bought, restock alerts, referral, receipt and the privacy history (G-12).
class MyPageService implements MyPageServiceInterface {
  final MyPageRepositoryInterface myPageRepository;
  MyPageService({required this.myPageRepository});

  /// Safety stop for the "load every page" helpers (wishlist ≤ 200, restock ≤ 50 by default).
  static const int _maxPages = 10;

  @override
  Future<ApiResult<IPage<WishModel>>> getWishlist(String storeId, int page) =>
      myPageRepository.getWishlist(
        storeId: storeId,
        page: page,
        size: AppConstants.pageSize,
      );

  @override
  Future<ApiResult<Set<String>>> getWishedIds() async {
    final ids = <String>{};
    for (var page = 0; page < _maxPages; page++) {
      final r = await myPageRepository.getWishlist(
        page: page,
        size: AppConstants.myPageMaxPageSize,
      );
      if (!r.isSuccess) {
        return ApiResult(
          statusCode: r.statusCode,
          result: false,
          code: r.code,
          message: r.message,
        );
      }
      final data = r.data ?? const IPage<WishModel>();
      ids.addAll(data.content.map((w) => w.itemId).whereType<String>());
      if (data.last || data.content.isEmpty) break;
    }
    return ApiResult(statusCode: 200, data: ids);
  }

  @override
  Future<ApiResult<void>> setWished(String itemId, String storeId, bool wish) =>
      wish
      ? myPageRepository.addWish(itemId, storeId)
      : myPageRepository.removeWish(itemId);

  @override
  Set<String> toggled(Set<String> ids, String itemId) =>
      ids.contains(itemId) ? ({...ids}..remove(itemId)) : {...ids, itemId};

  @override
  Set<String> rolledBack(
    Set<String> ids,
    String itemId, {
    required bool wish,
  }) => wish ? ({...ids}..remove(itemId)) : {...ids, itemId};

  @override
  Future<ApiResult<IPage<FrequentItemModel>>> getFrequentItems(
    String storeId,
    int page,
  ) => myPageRepository.getFrequentItems(storeId, page, AppConstants.pageSize);

  @override
  Future<ApiResult<RestockAlertModel>> subscribeRestock(
    String itemId,
    String storeId,
  ) => myPageRepository.subscribeRestock(itemId, storeId);

  @override
  Future<ApiResult<IPage<RestockAlertModel>>> getRestockAlerts(
    RestockStatus status,
    int page,
  ) => myPageRepository.getRestockAlerts(status, page, AppConstants.pageSize);

  @override
  Future<ApiResult<List<RestockAlertModel>>> getWaitingAlerts() async {
    final rows = <RestockAlertModel>[];
    for (var page = 0; page < _maxPages; page++) {
      final r = await myPageRepository.getRestockAlerts(
        RestockStatus.waiting,
        page,
        AppConstants.myPageMaxPageSize,
      );
      if (!r.isSuccess) {
        return ApiResult(
          statusCode: r.statusCode,
          result: false,
          code: r.code,
          message: r.message,
        );
      }
      final data = r.data ?? const IPage<RestockAlertModel>();
      rows.addAll(data.content);
      if (data.last || data.content.isEmpty) break;
    }
    return ApiResult(statusCode: 200, data: rows);
  }

  @override
  Future<ApiResult<void>> cancelRestock(String id) =>
      myPageRepository.cancelRestock(id);

  @override
  RestockAlertModel? waitingFor(
    List<RestockAlertModel> waiting,
    String itemId,
    String storeId,
  ) {
    for (final a in waiting) {
      if (a.status == RestockStatus.waiting &&
          a.itemId == itemId &&
          a.storeId == storeId) {
        return a;
      }
    }
    return null;
  }

  @override
  Future<ApiResult<ReferralModel>> getReferral() =>
      myPageRepository.getReferral();

  @override
  bool canApplyCode(ReferralModel? referral) =>
      referral != null && !referral.codeApplied;

  @override
  String normalizeCode(String raw) => raw.trim().toUpperCase();

  @override
  String? validateCode(String raw, ReferralModel? referral) {
    final code = normalizeCode(raw);
    if (!canApplyCode(referral)) return 'ref_already_applied';
    if (code.isEmpty) return 'ref_code_required';
    if (code.length > AppConstants.referralCodeMax) return 'ref_code_too_long';
    if (code == referral?.code?.toUpperCase()) return 'ref_code_own';
    return null;
  }

  @override
  Future<ApiResult<ReferralModel>> applyReferral(String raw) =>
      myPageRepository.applyReferral(normalizeCode(raw));

  @override
  Future<ApiResult<ReceiptModel>> getReceipt(String orderNo) =>
      myPageRepository.getReceipt(orderNo);

  @override
  List<ReceiptRow> receiptRows(ReceiptModel r) => [
    ReceiptRow('rc_subtotal', r.subtotal),
    if (r.promoDiscount != 0) ReceiptRow('rc_promo_discount', -r.promoDiscount),
    if (r.couponDiscount != 0)
      ReceiptRow('rc_coupon_discount', -r.couponDiscount),
    if (r.pointsUsed != 0) ReceiptRow('rc_points_used', -r.pointsUsed),
    if (r.deliveryFee != 0) ReceiptRow('rc_delivery_fee', r.deliveryFee),
    if (r.bagFee != 0) ReceiptRow('rc_bag_fee', r.bagFee),
    ReceiptRow('rc_total', r.total, emphasis: r.adjustedAmount == 0),
    if (r.adjustedAmount != 0) ...[
      ReceiptRow('rc_adjusted', -r.adjustedAmount),
      ReceiptRow('rc_paid_amount', r.paidAmount, emphasis: true),
    ],
  ];

  @override
  Future<ApiResult<List<PrivacyEventModel>>> getPrivacyHistory() =>
      myPageRepository.getPrivacyHistory();
}
