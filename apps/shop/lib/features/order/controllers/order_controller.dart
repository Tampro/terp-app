import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';
import 'package:homeplus_express/features/order/domain/models/pay_result.dart';
import 'package:homeplus_express/features/order/screens/payment_web_screen.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-11 my orders (newest first, paged) and one order's detail with its actions: pay (C-10, Smartro pay page in a
/// WebView), sandbox pay (debug builds), cancel (before payment, or a paid order still READY — AP-05).
class OrderController extends GetxController {
  final OrderServiceInterface orderService;
  OrderController({required this.orderService});

  late final Paginator<OrderModel> orders = Paginator(orderService.getList);

  OrderModel? order;
  bool isLoading = false;
  bool isActing = false;
  ApiResult<dynamic>? error;

  int? mileageBalance;

  Future<void> getOrder(String orderNo, {bool reset = true}) async {
    if (reset) {
      order = null;
    }
    isLoading = true;
    error = null;
    update();
    final result = await orderService.get(orderNo);
    isLoading = false;
    if (result.isSuccess) {
      order = result.data;
    } else {
      error = result;
    }
    update();
  }

  /// POST …/payments prepares the Smartro payment; its `payUrl` opens in [PaymentWebScreen]. The backend approves on
  /// Smartro's return, so the order is re-read afterwards (polled briefly while the result is PENDING).
  Future<void> pay(String orderNo) => _act(() async {
    final prepared = await orderService.preparePayment(orderNo);
    if (!prepared.isSuccess) {
      ApiChecker.checkApi(prepared);
      return;
    }
    final data = prepared.data;
    final payUrl = data is Map ? data['payUrl']?.toString() : null;
    if (payUrl == null || payUrl.isEmpty) {
      showCustomSnackBar('ord_pay_unavailable'.tr);
      return;
    }
    final result = await Get.to<PayResult>(
      () => PaymentWebScreen(payUrl: payUrl),
    );
    await _afterPay(orderNo, result?.outcome ?? PayOutcome.stopped);
  });

  Future<void> _afterPay(String orderNo, PayOutcome outcome) async {
    await getOrder(orderNo, reset: false);
    if (outcome == PayOutcome.pending ||
        (outcome == PayOutcome.approved &&
            order?.status == OrderStatus.pendingPayment)) {
      // payment.approved reaches order-service through the outbox: wait a little for PAID.
      for (
        var i = 0;
        i < 5 && order?.status == OrderStatus.pendingPayment;
        i++
      ) {
        await Future<void>.delayed(const Duration(seconds: 2));
        await getOrder(orderNo, reset: false);
      }
    }
    final status = order?.status;
    if (status == OrderStatus.paid) {
      showCustomSnackBar('ord_pay_done'.tr, isError: false);
    } else if (outcome == PayOutcome.failed ||
        status == OrderStatus.paymentFailed) {
      showCustomSnackBar('ord_pay_failed'.tr);
    } else if (outcome == PayOutcome.expired) {
      showCustomSnackBar('ord_pay_expired'.tr);
    } else if (outcome == PayOutcome.pending ||
        outcome == PayOutcome.approved) {
      showCustomSnackBar('ord_pay_pending'.tr, isError: false);
    }
  }

  /// Development backends only (404 in production): the fake PG approves or declines.
  Future<void> sandboxPay(String orderNo, {required bool approve}) =>
      _act(() async {
        final result = await orderService.sandboxPay(orderNo, approve: approve);
        if (!result.isSuccess) ApiChecker.checkApi(result);
        await getOrder(orderNo, reset: false);
      });

  Future<void> cancel(String orderNo, {String? reason}) => _act(() async {
    final result = await orderService.cancel(orderNo, reason: reason);
    if (result.isSuccess) {
      order = result.data;
    } else {
      ApiChecker.checkApi(result);
    }
  });

  Future<void> _act(Future<void> Function() action) async {
    if (isActing) return;
    isActing = true;
    update();
    await action();
    isActing = false;
    update();
    orders.refresh();
  }

  Future<void> getMileageBalance() async {
    final result = await orderService.getMileage();
    mileageBalance = result.isSuccess ? result.data?.balance : null;
    update();
  }

  @override
  void onClose() {
    orders.dispose();
    super.onClose();
  }
}
