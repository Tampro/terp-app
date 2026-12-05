import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// P9 wishlist (찜): the wished item ids behind every heart, and the list at the selected store. A heart changes at
/// once and rolls back when the call fails. Guests are asked to log in / join.
class WishlistController extends GetxController {
  final MyPageServiceInterface myPageService;
  final AuthController authController;
  final StoreController storeController;

  WishlistController({
    required this.myPageService,
    required this.authController,
    required this.storeController,
  });

  /// null until loaded (or for guests).
  Set<String>? wishedIds;

  /// Item ids whose heart call is in flight.
  final Set<String> busyItems = {};

  late final Paginator<WishModel> list = Paginator(_page);

  bool _member = false;
  void Function()? _removeAuthListener;

  Future<ApiResult<IPage<WishModel>>> _page(int page) async {
    final storeId = storeController.storeId;
    if (storeId == null) {
      return const ApiResult(statusCode: 200, data: IPage());
    }
    return myPageService.getWishlist(storeId, page);
  }

  @override
  void onInit() {
    super.onInit();
    _member = authController.isMember;
    _removeAuthListener = authController.addListener(_onAuthChanged);
    loadIds();
  }

  void _onAuthChanged() {
    if (authController.isMember == _member) return;
    _member = authController.isMember;
    wishedIds = null;
    list.clear();
    loadIds();
  }

  Future<void> loadIds() async {
    if (!authController.isMember) {
      wishedIds = null;
      update();
      return;
    }
    final r = await myPageService.getWishedIds();
    if (r.isSuccess) {
      wishedIds = r.data;
      update();
    }
  }

  bool isWished(String? itemId) =>
      itemId != null && (wishedIds?.contains(itemId) ?? false);

  /// Adds / removes [itemId] at the selected store. Returns true when the change was kept.
  Future<bool> toggle(String itemId) async {
    if (!authController.requireMember()) return false;
    final storeId = storeController.storeId;
    if (storeId == null || busyItems.contains(itemId)) return false;
    final before = wishedIds ?? <String>{};
    final wish = !before.contains(itemId);
    wishedIds = myPageService.toggled(before, itemId);
    busyItems.add(itemId);
    update();
    final r = await myPageService.setWished(itemId, storeId, wish);
    busyItems.remove(itemId);
    if (!r.isSuccess) {
      wishedIds = myPageService.rolledBack(
        wishedIds ?? const {},
        itemId,
        wish: wish,
      );
      ApiChecker.checkApi(r);
    }
    update();
    return r.isSuccess;
  }

  /// Removes from the list screen, then reloads it.
  Future<void> remove(String itemId) async {
    if (!isWished(itemId)) {
      wishedIds = {...?wishedIds, itemId};
    }
    if (await toggle(itemId)) await list.refresh();
  }

  @override
  void onClose() {
    _removeAuthListener?.call();
    list.dispose();
    super.onClose();
  }
}
