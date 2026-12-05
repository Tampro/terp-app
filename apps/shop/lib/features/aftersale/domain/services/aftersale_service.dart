import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/repositories/aftersale_repository_interface.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service_interface.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// C-12 returns and exchanges of a DELIVERED order within the return window (30 days, Asia/Seoul). The backend decides
/// the window and the quantities left (RET_001..005, EXC_001..003); the app only blocks what is plainly wrong.
class AftersaleService implements AftersaleServiceInterface {
  static const int noteMax = 500;
  static const int linesMax = 100;

  final AftersaleRepositoryInterface aftersaleRepository;
  AftersaleService({required this.aftersaleRepository});

  /// Units of a line that can still be asked for: ordered minus removed before pick-up.
  static int returnable(OrderLineModel line) =>
      (line.quantity - line.cancelledQuantity).clamp(0, line.quantity);

  /// The lines picked with a quantity > 0, each capped by [returnable].
  static Map<String, int> pickedLines(
    List<OrderLineModel> lines,
    Map<String, int> picked,
  ) {
    final out = <String, int>{};
    for (final l in lines) {
      final id = l.itemId;
      if (id == null) continue;
      final q = (picked[id] ?? 0).clamp(0, returnable(l));
      if (q > 0) out[id] = q;
    }
    return out;
  }

  /// i18n key of what is wrong with the request, or null.
  static String? problem(AftersaleKind kind, AftersaleRequestBody body) {
    if (!AftersaleReason.allowedFor(kind).contains(body.reason)) {
      return 'as_exchange_note';
    }
    if (body.lines.isEmpty || body.lines.values.any((q) => q < 1)) {
      return 'as_pick_one';
    }
    if (body.lines.length > linesMax) return 'as_pick_one';
    return null;
  }

  @override
  Future<ApiResult<List<AftersaleRequestModel>>> getRequests(
    String orderNo,
  ) async {
    final results = await Future.wait([
      aftersaleRepository.getRequests(AftersaleKind.ret, orderNo),
      aftersaleRepository.getRequests(AftersaleKind.exchange, orderNo),
    ]);
    final failed = results.where((r) => !r.isSuccess);
    if (failed.isNotEmpty) {
      final f = failed.first;
      return ApiResult(
        statusCode: f.statusCode,
        result: false,
        code: f.code,
        message: f.message,
        errors: f.errors,
      );
    }
    final all = [for (final r in results) ...?r.data]
      ..sort((a, b) => (b.createdDate ?? '').compareTo(a.createdDate ?? ''));
    return ApiResult(statusCode: 200, data: all);
  }

  @override
  Future<ApiResult<AftersaleRequestModel>> request(
    AftersaleKind kind,
    String orderNo,
    AftersaleRequestBody body,
  ) async {
    final p = problem(kind, body);
    if (p != null) {
      return ApiResult(
        statusCode: 400,
        result: false,
        code: localProblemCode,
        message: p,
      );
    }
    return aftersaleRepository.request(kind, orderNo, body);
  }

  @override
  Future<ApiResult<IPage<AftersaleRequestModel>>> getMine(
    AftersaleKind kind,
    int page, {
    String? status,
  }) => aftersaleRepository.getMine(
    kind,
    AftersaleStatus.forKind(kind).contains(status) ? status : null,
    page,
    AppConstants.pageSize,
  );

  @override
  Future<ApiResult<AftersaleRequestModel>> getOne(
    AftersaleKind kind,
    String number,
  ) => aftersaleRepository.getOne(kind, number);

  @override
  Future<ApiResult<AftersaleRequestModel>> cancel(
    AftersaleRequestModel request,
  ) async {
    final no = request.number;
    if (no == null || !request.isCancellable) {
      return const ApiResult(
        statusCode: 400,
        result: false,
        code: localProblemCode,
        message: 'as_cancel_not_allowed',
      );
    }
    return aftersaleRepository.cancel(request.kind, no);
  }

  /// Code of a refusal made in the app (message = i18n key), never sent by the backend.
  static const String localProblemCode = 'APP_VALIDATION';
}
