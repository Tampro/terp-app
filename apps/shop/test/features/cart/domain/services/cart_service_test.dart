import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/repositories/cart_repository_interface.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';

class _Repo implements CartRepositoryInterface {
  int? sentQuantity;
  String? sentCoupon;
  int? sentPoints;

  static const _ok = ApiResult<CartModel>(statusCode: 200, data: CartModel());

  @override
  Future<ApiResult<CartModel>> getCart(
    String storeId, {
    String? walletCouponId,
    int? usePoints,
  }) async {
    sentCoupon = walletCouponId;
    sentPoints = usePoints;
    return _ok;
  }

  @override
  Future<ApiResult<CartModel>> setQuantity(
    String storeId,
    String itemId,
    int quantity,
  ) async {
    sentQuantity = quantity;
    return _ok;
  }

  @override
  Future<ApiResult<CartModel>> remove(String storeId, String itemId) async =>
      _ok;
  @override
  Future<ApiResult<CartModel>> setBag(
    String storeId,
    bool bagRequested,
  ) async => _ok;
  @override
  Future<ApiResult<List<PlusOneModel>>> getPlusOne(String storeId) async =>
      const ApiResult(statusCode: 200, data: []);
}

void main() {
  test('max quantity is 99 or the lower purchase limit', () {
    expect(CartService.maxQuantity(null), 99);
    expect(CartService.maxQuantity(0), 99);
    expect(CartService.maxQuantity(5), 5);
    expect(CartService.maxQuantity(150), 99);
  });

  test('quantity is clamped to 1..min(99, limit)', () {
    expect(CartService.clampQuantity(0, null), 1);
    expect(CartService.clampQuantity(-3, 5), 1);
    expect(CartService.clampQuantity(7, 5), 5);
    expect(CartService.clampQuantity(120, null), 99);
    expect(CartService.clampQuantity(4, 5), 4);
  });

  test('setQuantity sends the clamped value', () async {
    final repo = _Repo();
    final service = CartService(cartRepository: repo);
    await service.setQuantity('7', '101', 12, purchaseLimitQty: 3);
    expect(repo.sentQuantity, 3);
    await service.setQuantity('7', '101', 0);
    expect(repo.sentQuantity, 1);
  });

  test('preview passes walletCouponId and points', () async {
    final repo = _Repo();
    await CartService(cartRepository: repo)
        .getCart('7', walletCouponId: '31', usePoints: 1000);
    expect(repo.sentCoupon, '31');
    expect(repo.sentPoints, 1000);
  });

  test('ORD_029 is the age block', () {
    expect(
      CartService.isAgeBlocked(
        const ApiResult(statusCode: 400, result: false, code: 'ORD_029'),
      ),
      isTrue,
    );
    expect(CartService.isAgeBlocked(const ApiResult(statusCode: 200)), isFalse);
  });

  test('while blocked the quantity only goes down', () {
    expect(CartService.lineMax(3, null, blocked: false), 99);
    expect(CartService.lineMax(3, 5, blocked: false), 5);
    expect(CartService.lineMax(3, 5, blocked: true), 3);
    expect(CartService.allowedWhileBlocked(3, 2), isTrue);
    expect(CartService.allowedWhileBlocked(3, 4), isFalse);
    expect(CartService.allowedWhileBlocked(3, 3), isFalse);
  });

  test('ORD_032 / ORD_033 ask for a refresh', () {
    expect(
      CartService.isOrderBlocked(
        const ApiResult(statusCode: 400, result: false, code: 'ORD_032'),
      ),
      isTrue,
    );
    expect(
      CartService.isOrderBlocked(
        const ApiResult(statusCode: 400, result: false, code: 'ORD_033'),
      ),
      isTrue,
    );
    expect(
      CartService.isOrderBlocked(
        const ApiResult(statusCode: 400, result: false, code: 'ORD_002'),
      ),
      isFalse,
    );
  });
}
