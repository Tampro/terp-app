import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/repositories/cart_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class CartRepository implements CartRepositoryInterface {
  final ApiClient apiClient;
  CartRepository({required this.apiClient});

  static CartModel _cart(dynamic d) =>
      d is Map<String, dynamic> ? CartModel.fromJson(d) : const CartModel();

  /// Never sends the removed coupon-code field: the backend refuses it (CPN_018).
  @override
  Future<ApiResult<CartModel>> getCart(
    String storeId, {
    String? walletCouponId,
    int? usePoints,
  }) => apiClient.getData(
    AppConstants.cart(storeId),
    query: {
      'walletCouponId': walletCouponId,
      if (usePoints != null && usePoints > 0) 'usePoints': usePoints,
    },
    parse: _cart,
  );

  @override
  Future<ApiResult<CartModel>> setQuantity(
    String storeId,
    String itemId,
    int quantity,
  ) => apiClient.putData(AppConstants.cartItem(storeId, itemId), {
    'quantity': quantity,
  }, parse: _cart);

  @override
  Future<ApiResult<CartModel>> remove(String storeId, String itemId) =>
      apiClient.deleteData(
        AppConstants.cartItem(storeId, itemId),
        parse: _cart,
      );

  @override
  Future<ApiResult<CartModel>> setBag(String storeId, bool bagRequested) =>
      apiClient.putData(AppConstants.cartBag(storeId), {
        'bagRequested': bagRequested,
      }, parse: _cart);

  @override
  Future<ApiResult<List<PlusOneModel>>> getPlusOne(String storeId) => apiClient
      .getData(AppConstants.plusOne(storeId), parse: PlusOneModel.listFromJson);
}
