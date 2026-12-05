import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// P9 restock alerts (재입고 알림): ask on a sold-out item, cancel while WAITING, list by status. There is no customer
/// push yet (AP-01/02): a NOTIFIED alert is shown in the app's list as "back in stock".
class RestockController extends GetxController {
  final MyPageServiceInterface myPageService;
  final AuthController authController;

  RestockController({
    required this.myPageService,
    required this.authController,
  });

  /// Every WAITING alert; null until loaded (or for guests).
  List<RestockAlertModel>? waiting;
  bool isActing = false;

  late final Map<RestockStatus, Paginator<RestockAlertModel>> lists = {
    for (final s in RestockStatus.values)
      s: Paginator((page) => myPageService.getRestockAlerts(s, page)),
  };

  bool _member = false;
  void Function()? _removeAuthListener;

  @override
  void onInit() {
    super.onInit();
    _member = authController.isMember;
    _removeAuthListener = authController.addListener(() {
      if (authController.isMember == _member) return;
      _member = authController.isMember;
      waiting = null;
      for (final p in lists.values) {
        p.clear();
      }
      loadWaiting();
    });
    loadWaiting();
  }

  Future<void> loadWaiting() async {
    if (!authController.isMember) {
      waiting = null;
      update();
      return;
    }
    final r = await myPageService.getWaitingAlerts();
    if (r.isSuccess) {
      waiting = r.data;
      update();
    }
  }

  RestockAlertModel? waitingFor(String? itemId, String? storeId) =>
      itemId == null || storeId == null
      ? null
      : myPageService.waitingFor(waiting ?? const [], itemId, storeId);

  Future<void> subscribe(String itemId, String storeId) async {
    if (!authController.requireMember() || isActing) return;
    isActing = true;
    update();
    final r = await myPageService.subscribeRestock(itemId, storeId);
    isActing = false;
    if (r.isSuccess && r.data != null) {
      waiting = [r.data!, ...?waiting];
      showCustomSnackBar('rs_subscribed'.tr, isError: false);
      lists[RestockStatus.waiting]!.clear();
    } else {
      ApiChecker.checkApi(r);
    }
    update();
  }

  Future<void> cancel(RestockAlertModel alert) async {
    final id = alert.id;
    if (id == null || isActing) return;
    isActing = true;
    update();
    final r = await myPageService.cancelRestock(id);
    isActing = false;
    if (r.isSuccess) {
      waiting = [...?waiting?.where((a) => a.id != id)];
      showCustomSnackBar('rs_cancelled'.tr, isError: false);
      await lists[RestockStatus.waiting]!.refresh();
    } else {
      ApiChecker.checkApi(r);
      // MYP_006: already notified or gone; show the current state.
      await loadWaiting();
    }
    update();
  }

  @override
  void onClose() {
    _removeAuthListener?.call();
    for (final p in lists.values) {
      p.dispose();
    }
    super.onClose();
  }
}
