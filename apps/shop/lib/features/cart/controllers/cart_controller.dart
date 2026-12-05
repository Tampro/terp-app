import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service_interface.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';

/// C-08 the member's cart at the selected store (server side, so it follows the member across devices). Every change
/// answers with the whole cart, shown as is. Reloads when the store or the session changes.
class CartController extends GetxController {
  final CartServiceInterface cartService;
  final StoreController storeController;
  final AuthController authController;

  CartController({
    required this.cartService,
    required this.storeController,
    required this.authController,
  });

  CartModel? cart;
  bool isLoading = false;

  /// The last failed load (shown with retry while there is no cart).
  ApiResult<dynamic>? error;

  /// Item ids whose line change is in flight (their buttons are disabled).
  final Set<String> busyItems = {};
  List<PlusOneModel> plusOne = const [];

  String? _storeId;
  bool _member = false;
  void Function()? _removeStoreListener;
  void Function()? _removeAuthListener;

  /// Store paused or shop under maintenance (from the cart or the shop status): no increase, no checkout.
  bool get ordersBlocked =>
      cart?.ordersBlocked == true || storeController.ordersBlocked;

  /// The add-to-cart button is on unless orders are blocked (login / join is asked when needed).
  bool get isAvailable => !ordersBlocked;

  @override
  void onInit() {
    super.onInit();
    _storeId = storeController.storeId;
    _member = authController.isMember;
    _removeStoreListener = storeController.addListener(_onContextChanged);
    _removeAuthListener = authController.addListener(_onContextChanged);
    getCart();
  }

  void _onContextChanged() {
    final storeId = storeController.storeId;
    final member = authController.isMember;
    if (storeId == _storeId && member == _member) return;
    _storeId = storeId;
    _member = member;
    cart = null;
    plusOne = const [];
    getCart();
  }

  Future<void> getCart() async {
    final storeId = storeController.storeId;
    if (storeId == null || !authController.isMember) {
      cart = null;
      error = null;
      update();
      return;
    }
    isLoading = true;
    error = null;
    update();
    final result = await cartService.getCart(storeId);
    if (storeId != storeController.storeId) return;
    isLoading = false;
    if (result.isSuccess) {
      cart = result.data;
    } else {
      error = result;
    }
    update();
    _loadPlusOne(storeId);
  }

  Future<void> _loadPlusOne(String storeId) async {
    final result = await cartService.getPlusOne(storeId);
    if (result.isSuccess && storeId == storeController.storeId) {
      plusOne = result.data ?? const [];
      update();
    }
  }

  /// The running N+1 program of [itemId] at the selected store, if any.
  PlusOneModel? plusOneFor(String? itemId) => itemId == null
      ? null
      : plusOne.firstWhereOrNull((p) => p.itemIds.contains(itemId));

  Future<void> setQuantity(CartLineModel line, int quantity) async {
    if (ordersBlocked &&
        !CartService.allowedWhileBlocked(line.quantity, quantity)) {
      return;
    }
    return _change(
      line.itemId,
      (storeId, itemId) => cartService.setQuantity(
        storeId,
        itemId,
        quantity,
        purchaseLimitQty: line.purchaseLimitQty,
      ),
    );
  }

  Future<void> remove(CartLineModel line) =>
      _change(line.itemId, cartService.remove);

  Future<void> setBag(bool bagRequested) async {
    final storeId = storeController.storeId;
    if (storeId == null) return;
    final result = await cartService.setBag(storeId, bagRequested);
    _apply(result, storeId);
  }

  Future<void> _change(
    String? itemId,
    Future<ApiResult<CartModel>> Function(String storeId, String itemId) call,
  ) async {
    final storeId = storeController.storeId;
    if (storeId == null || itemId == null || busyItems.contains(itemId)) {
      return;
    }
    busyItems.add(itemId);
    update();
    final result = await call(storeId, itemId);
    busyItems.remove(itemId);
    _apply(result, storeId);
  }

  void _apply(ApiResult<CartModel> result, String storeId) {
    if (result.isSuccess && storeId == storeController.storeId) {
      cart = result.data;
    } else if (!result.isSuccess) {
      ApiChecker.checkApi(result);
      refreshIfBlocked(result);
    }
    update();
  }

  /// ORD_032 / ORD_033 after the message was shown: read the cart and the shop status again.
  void refreshIfBlocked(ApiResult<dynamic> result) {
    if (!CartService.isOrderBlocked(result)) return;
    getCart();
    storeController.refreshStatus();
  }

  /// Puts [item] with [quantity] (PUT sets the line's quantity). Asks for login / join, and for the 19+ check first
  /// when the item needs it. Returns true when the item was added.
  Future<bool> addToCart(
    String storeId,
    ItemModel item, {
    int quantity = 1,
  }) async {
    final itemId = item.itemId;
    if (itemId == null || item.soldOut || ordersBlocked) return false;
    if (!authController.requireMember()) return false;
    if (item.is19Plus && !await authController.askAgeVerification()) {
      return false;
    }
    var result = await cartService.setQuantity(
      storeId,
      itemId,
      quantity,
      purchaseLimitQty: item.purchaseLimitQty,
    );
    // The backend knows better than the cached membership: verify, then add again.
    if (CartService.isAgeBlocked(result) &&
        await authController.askAgeVerification(
          message: result.message,
          force: true,
        )) {
      result = await cartService.setQuantity(
        storeId,
        itemId,
        quantity,
        purchaseLimitQty: item.purchaseLimitQty,
      );
    }
    if (!result.isSuccess) {
      if (!CartService.isAgeBlocked(result)) ApiChecker.checkApi(result);
      refreshIfBlocked(result);
      return false;
    }
    if (storeId == storeController.storeId) {
      cart = result.data;
      update();
    }
    return true;
  }

  @override
  void onClose() {
    _removeStoreListener?.call();
    _removeAuthListener?.call();
    super.onClose();
  }
}
