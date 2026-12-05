import 'dart:math' as math;

import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/repositories/cart_repository_interface.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service_interface.dart';

class CartService implements CartServiceInterface {
  /// The backend accepts 1–99 per line (QuantityForm) and at most the item's purchase limit (ORD_002).
  static const int maxPerLine = 99;

  final CartRepositoryInterface cartRepository;
  CartService({required this.cartRepository});

  /// The "+" limit: 99 or the item's purchase limit when it is lower.
  static int maxQuantity(int? purchaseLimitQty) =>
      purchaseLimitQty == null || purchaseLimitQty < 1
      ? maxPerLine
      : math.min(maxPerLine, purchaseLimitQty);

  static int clampQuantity(int quantity, int? purchaseLimitQty) =>
      quantity.clamp(1, maxQuantity(purchaseLimitQty));

  /// The "+" limit of a cart line: while orders are blocked (paused / maintenance) the quantity may only go down.
  static int lineMax(
    int quantity,
    int? purchaseLimitQty, {
    required bool blocked,
  }) => blocked ? quantity : maxQuantity(purchaseLimitQty);

  /// A quantity change the backend accepts while orders are blocked: lowering only (removal is a DELETE).
  static bool allowedWhileBlocked(int current, int next) => next < current;

  /// ORD_032 store paused / ORD_033 shop under maintenance: the cart and the status are stale, read them again.
  static bool isOrderBlocked(ApiResult<dynamic> result) =>
      result.code == 'ORD_032' || result.code == 'ORD_033';

  /// ORD_029: a 19+ item and a member who has not passed age verification.
  static bool isAgeBlocked(ApiResult<dynamic> result) =>
      result.code == 'ORD_029';

  @override
  Future<ApiResult<CartModel>> getCart(
    String storeId, {
    String? walletCouponId,
    int? usePoints,
  }) => cartRepository.getCart(
    storeId,
    walletCouponId: walletCouponId,
    usePoints: usePoints,
  );

  @override
  Future<ApiResult<CartModel>> setQuantity(
    String storeId,
    String itemId,
    int quantity, {
    int? purchaseLimitQty,
  }) => cartRepository.setQuantity(
    storeId,
    itemId,
    clampQuantity(quantity, purchaseLimitQty),
  );

  @override
  Future<ApiResult<CartModel>> remove(String storeId, String itemId) =>
      cartRepository.remove(storeId, itemId);

  @override
  Future<ApiResult<CartModel>> setBag(String storeId, bool bagRequested) =>
      cartRepository.setBag(storeId, bagRequested);

  @override
  Future<ApiResult<List<PlusOneModel>>> getPlusOne(String storeId) =>
      cartRepository.getPlusOne(storeId);
}
