import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service_interface.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';

/// C-12 one order's returns / exchanges and the request form (line picking, reason, note).
class AftersaleController extends GetxController {
  final AftersaleServiceInterface aftersaleService;
  final OrderServiceInterface orderService;
  AftersaleController({
    required this.aftersaleService,
    required this.orderService,
  });

  String? orderNo;
  List<AftersaleRequestModel>? requests;
  ApiResult<dynamic>? error;
  bool isLoading = false;

  // Request form
  OrderModel? order;
  ApiResult<dynamic>? orderError;
  final Map<String, int> picked = {};
  AftersaleReason? reason;
  bool isSubmitting = false;

  Future<void> getRequests(String no) async {
    if (orderNo != no) requests = null;
    orderNo = no;
    isLoading = true;
    error = null;
    update();
    final r = await aftersaleService.getRequests(no);
    if (orderNo != no) return;
    isLoading = false;
    if (r.isSuccess) {
      requests = r.data ?? const [];
    } else {
      error = r;
    }
    update();
  }

  /// Resets the form for [kind] and loads the order's lines.
  Future<void> startRequest(String no, AftersaleKind kind) async {
    order = null;
    orderError = null;
    picked.clear();
    reason = AftersaleReason.allowedFor(kind).first;
    update();
    final r = await orderService.get(no);
    if (r.isSuccess) {
      order = r.data;
    } else {
      orderError = r;
    }
    update();
  }

  void setQuantity(OrderLineModel line, int quantity) {
    final id = line.itemId;
    if (id == null) return;
    picked[id] = quantity.clamp(0, AftersaleService.returnable(line));
    update();
  }

  void setReason(AftersaleReason? r) {
    reason = r;
    update();
  }

  /// True when the request was sent.
  Future<bool> submit(AftersaleKind kind, String no, String note) async {
    final o = order;
    final r = reason;
    if (o == null || r == null || isSubmitting) return false;
    isSubmitting = true;
    update();
    final result = await aftersaleService.request(
      kind,
      no,
      AftersaleRequestBody(
        reason: r,
        note: note,
        lines: AftersaleService.pickedLines(o.lines, picked),
      ),
    );
    isSubmitting = false;
    update();
    if (!result.isSuccess) {
      if (result.code == AftersaleService.localProblemCode) {
        showCustomSnackBar(result.message?.tr);
      } else {
        ApiChecker.checkApi(result);
      }
      return false;
    }
    showCustomSnackBar('as_sent'.tr, isError: false);
    getRequests(no);
    return true;
  }
}
