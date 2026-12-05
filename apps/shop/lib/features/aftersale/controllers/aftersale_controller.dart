import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service_interface.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-12 one order's returns / exchanges, the request form (line picking, reason, note), my returns / exchanges across
/// orders (paged, status filter) and one request's detail with its cancel.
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

  // My returns / exchanges (all orders)
  final Map<AftersaleKind, String?> statusFilter = {
    for (final k in AftersaleKind.values) k: null,
  };
  late final Map<AftersaleKind, Paginator<AftersaleRequestModel>> mine = {
    for (final k in AftersaleKind.values) k: Paginator(_mineFetcher(k)),
  };

  // Detail
  AftersaleRequestModel? detail;
  ApiResult<dynamic>? detailError;
  bool isCancelling = false;

  PageFetcher<AftersaleRequestModel> _mineFetcher(AftersaleKind kind) {
    final status = statusFilter[kind];
    return (page) => aftersaleService.getMine(kind, page, status: status);
  }

  /// [status] null = all statuses.
  Future<void> setStatusFilter(AftersaleKind kind, String? status) {
    statusFilter[kind] = status;
    update();
    return mine[kind]!.reset(_mineFetcher(kind));
  }

  Future<void> loadDetail(AftersaleKind kind, String number) async {
    if (detail?.kind != kind || detail?.number != number) detail = null;
    detailError = null;
    update();
    final r = await aftersaleService.getOne(kind, number);
    if (r.isSuccess) {
      detail = r.data;
    } else {
      detailError = r;
    }
    update();
  }

  /// Withdraws the request shown in [detail]. On RET_009 / EXC_008 (already handled) the backend message is shown and
  /// the detail reloaded so the new status appears. True when cancelled.
  Future<bool> cancelDetail() async {
    final d = detail;
    if (d == null || isCancelling) return false;
    isCancelling = true;
    update();
    final r = await aftersaleService.cancel(d);
    isCancelling = false;
    update();
    if (!r.isSuccess) {
      if (r.code == AftersaleService.localProblemCode) {
        showCustomSnackBar(r.message?.tr);
      } else {
        ApiChecker.checkApi(r);
        final no = d.number;
        if (no != null && !r.isNetworkError) loadDetail(d.kind, no);
      }
      return false;
    }
    detail = r.data?.number == null ? d : r.data;
    update();
    showCustomSnackBar('as_cancel_done'.tr, isError: false);
    _refreshLists(d.kind);
    return true;
  }

  /// The "my" list of [kind] (when opened) and the per-order list (when it shows the same order) see the new status.
  void _refreshLists(AftersaleKind kind) {
    if (mine[kind]!.items != null) mine[kind]!.refresh();
    final no = orderNo;
    if (no != null && requests != null) getRequests(no);
  }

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
    if (mine[kind]!.items != null) mine[kind]!.refresh();
    return true;
  }

  @override
  void onClose() {
    for (final p in mine.values) {
      p.dispose();
    }
    super.onClose();
  }
}
