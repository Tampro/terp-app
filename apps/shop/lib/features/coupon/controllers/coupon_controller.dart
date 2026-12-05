import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-14 coupon wallet: my coupons by [WalletView] (one paged list per tab, loaded when first shown), the DOWNLOAD
/// coupons I can claim, and redeeming a one-time code. Refusals (CPN_005/007/010/011/013/014) are shown with the
/// backend's localized message.
class CouponController extends GetxController {
  final CouponServiceInterface couponService;
  CouponController({required this.couponService});

  late final Map<WalletView, Paginator<WalletEntryModel>> wallet = {
    for (final view in WalletView.values)
      view: Paginator((page) => couponService.getMyCoupons(view, page)),
  };
  late final Paginator<ClaimableCouponModel> claimable = Paginator(
    couponService.getClaimable,
  );

  /// Claimed in this session (the list's `claimed` comes from the last load).
  final Set<String> claimedIds = {};
  final Set<String> claiming = {};
  bool isRedeeming = false;

  bool isClaimed(ClaimableCouponModel c) =>
      c.claimed || claimedIds.contains(c.id);

  /// Loads the tab the first time it is shown; [refresh] reloads it.
  Future<void> openTab(WalletView view, {bool refresh = false}) {
    final list = wallet[view]!;
    if (!refresh && (list.items != null || list.isLoading)) {
      return Future.value();
    }
    return list.refresh();
  }

  /// Returns true when the coupon is now in my wallet.
  Future<bool> claim(ClaimableCouponModel coupon) async {
    final id = coupon.id;
    if (id == null || isClaimed(coupon) || claiming.contains(id)) return false;
    claiming.add(id);
    update();
    final result = await couponService.claim(id);
    claiming.remove(id);
    if (result.isSuccess) {
      claimedIds.add(id);
      showCustomSnackBar('coupon_claimed'.tr, isError: false);
      _walletChanged();
    } else {
      ApiChecker.checkApi(result);
    }
    update();
    return result.isSuccess;
  }

  /// Returns true when the code's coupon is now in my wallet.
  Future<bool> redeem(String code) async {
    if (isRedeeming) return false;
    isRedeeming = true;
    update();
    final result = await couponService.redeem(code);
    isRedeeming = false;
    update();
    if (!result.isSuccess) {
      if (result.code == 'COMMON_001' && result.message == null) {
        showCustomSnackBar('coupon_code_invalid'.tr);
      } else {
        ApiChecker.checkApi(result);
      }
      return false;
    }
    showCustomSnackBar('coupon_redeemed'.tr, isError: false);
    _walletChanged();
    return true;
  }

  /// A new entry is USABLE: reload that tab if it was shown.
  void _walletChanged() {
    final usable = wallet[WalletView.usable]!;
    if (usable.items != null) usable.refresh();
  }

  @override
  void onClose() {
    for (final list in wallet.values) {
      list.dispose();
    }
    claimable.dispose();
    super.onClose();
  }
}
