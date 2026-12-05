import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';

abstract class CartRepositoryInterface {
  /// [walletCouponId] / [usePoints] preview a coupon / points (refusals come back as couponError / pointsError).
  Future<ApiResult<CartModel>> getCart(
    String storeId, {
    String? walletCouponId,
    int? usePoints,
  });
  Future<ApiResult<CartModel>> setQuantity(
    String storeId,
    String itemId,
    int quantity,
  );
  Future<ApiResult<CartModel>> remove(String storeId, String itemId);
  Future<ApiResult<CartModel>> setBag(String storeId, bool bagRequested);
  Future<ApiResult<List<PlusOneModel>>> getPlusOne(String storeId);
}
