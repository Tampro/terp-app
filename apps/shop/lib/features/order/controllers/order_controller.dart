import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-11 my orders (newest first, paged) and one order's detail with its actions: pay (C-10, see [payNotReady]),
/// sandbox pay (debug builds), cancel before payment. A paid order's self-cancel is AP-05 and not built.
class OrderController extends GetxController {
  final OrderServiceInterface orderService;
  OrderController({required this.orderService});

  late final Paginator<OrderModel> orders = Paginator(orderService.getList);

  OrderModel? order;
  bool isLoading = false;
  bool isActing = false;
  ApiResult<dynamic>? error;

  /// The payment was prepared but the mobile Smartro page is backend gap AP-03: the screen says so.
  bool payNotReady = false;

  int? mileageBalance;

  Future<void> getOrder(String orderNo, {bool reset = true}) async {
    if (reset) {
      order = null;
      payNotReady = false;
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

  /// POST …/payments prepares the Smartro payment; the WebView flow waits for AP-03.
  Future<void> pay(String orderNo) => _act(() async {
    final result = await orderService.preparePayment(orderNo);
    if (result.isSuccess) {
      payNotReady = true;
    } else {
      ApiChecker.checkApi(result);
    }
  });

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
