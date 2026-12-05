import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service_interface.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';

/// C-09 checkout: address, substitution, note, points and a wallet coupon previewed through the cart
/// (GET cart?usePoints&walletCouponId; refusals come back as pointsError / couponError), then place → the order.
/// Never sends the removed coupon-code field (CPN_018).
class CheckoutController extends GetxController {
  final CartServiceInterface cartService;
  final OrderServiceInterface orderService;
  final StoreController storeController;
  final AddressController addressController;
  final AuthController authController;

  CheckoutController({
    required this.cartService,
    required this.orderService,
    required this.storeController,
    required this.addressController,
    required this.authController,
  });

  static const Set<String> _knownCodes = {
    'CPN_007',
    'CPN_008',
    'CPN_009',
    'CPN_010',
    'CPN_011',
    'CPN_012',
    'CPN_017',
    'CPN_019',
    'MIL_003',
    'MIL_004',
    'MIL_005',
    'MIL_006',
  };

  /// couponError / pointsError carry a code only: known codes get a translated text, others show as is.
  static String? codeText(String? code) => code == null
      ? null
      : (_knownCodes.contains(code) ? 'code_${code.toLowerCase()}'.tr : code);

  CartModel? cart;
  bool isLoading = false;
  ApiResult<dynamic>? error;
  bool isPlacing = false;

  String? _addressId;
  Substitution substitution = Substitution.allow;
  int balance = 0;
  int usePoints = 0;
  String? walletCouponId;

  /// ORD_014: the order of this store that already waits for payment.
  String? pendingOrderNo;

  String? get addressId =>
      _addressId != null && addressController.byId(_addressId) != null
      ? _addressId
      : addressController.defaultAddress?.id;

  UsableCouponModel? get selectedCoupon =>
      cart?.coupons.firstWhereOrNull((c) => c.walletCouponId == walletCouponId);

  /// Fresh state each time the screen opens.
  Future<void> start() async {
    _addressId = null;
    substitution = Substitution.allow;
    usePoints = 0;
    walletCouponId = null;
    pendingOrderNo = null;
    cart = null;
    await Future.wait([
      addressController.getAddresses(),
      _loadBalance(),
      preview(),
    ]);
  }

  Future<void> _loadBalance() async {
    final result = await orderService.getMileage();
    balance = result.isSuccess ? (result.data?.balance ?? 0) : 0;
    update();
  }

  Future<void> preview() async {
    final storeId = storeController.storeId;
    if (storeId == null) return;
    isLoading = true;
    error = null;
    update();
    final result = await cartService.getCart(
      storeId,
      walletCouponId: walletCouponId,
      usePoints: usePoints,
    );
    isLoading = false;
    if (result.isSuccess) {
      cart = result.data;
    } else {
      error = result;
    }
    update();
  }

  void selectAddress(String? id) {
    _addressId = id;
    update();
  }

  void setSubstitution(Substitution value) {
    substitution = value;
    update();
  }

  /// Floors to steps of 10 within the balance, then previews; returns the points applied.
  Future<int> applyPoints(String text) async {
    usePoints = OrderService.normalizePoints(text, balance);
    await preview();
    return usePoints;
  }

  Future<void> selectCoupon(String? id) async {
    walletCouponId = id;
    await preview();
  }

  PlaceOrderBody? buildBody(String note) {
    final address = addressId;
    if (address == null) return null;
    return PlaceOrderBody(
      addressId: address,
      substitution: substitution,
      note: note,
      usePoints: usePoints,
      walletCouponId: walletCouponId,
    );
  }

  /// Places the order and opens it; 19+ refusals ask for the verification and try again.
  Future<void> place(String note) async {
    final storeId = storeController.storeId;
    final body = buildBody(note);
    if (storeId == null || body == null || isPlacing) return;
    isPlacing = true;
    pendingOrderNo = null;
    update();
    var result = await orderService.place(storeId, body);
    if (CartService.isAgeBlocked(result) &&
        await authController.askAgeVerification(
          message: result.message,
          force: true,
        )) {
      result = await orderService.place(storeId, body);
    }
    isPlacing = false;
    update();
    if (result.isSuccess && result.data?.orderNo != null) {
      Get.find<CartController>().getCart();
      Get.offNamed(RouteHelper.getOrderDetailRoute(result.data!.orderNo!));
      return;
    }
    pendingOrderNo = OrderService.pendingOrderNo(result);
    if (!CartService.isAgeBlocked(result)) ApiChecker.checkApi(result);
    if (CartService.isOrderBlocked(result)) {
      // ORD_032 paused / ORD_033 maintenance: the preview and the status are stale.
      Get.find<CartController>().refreshIfBlocked(result);
      await preview();
    }
    update();
  }
}
