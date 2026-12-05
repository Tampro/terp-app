import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';

abstract class CartServiceInterface {
  Future<ApiResult<CartModel>> getCart(
    String storeId, {
    String? walletCouponId,
    int? usePoints,
  });

  /// [quantity] is clamped to 1..min(99, purchaseLimitQty) before it is sent.
  Future<ApiResult<CartModel>> setQuantity(
    String storeId,
    String itemId,
    int quantity, {
    int? purchaseLimitQty,
  });
  Future<ApiResult<CartModel>> remove(String storeId, String itemId);
  Future<ApiResult<CartModel>> setBag(String storeId, bool bagRequested);
  Future<ApiResult<List<PlusOneModel>>> getPlusOne(String storeId);
}
