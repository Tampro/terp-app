import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';
import 'package:homeplus_express/features/order/domain/repositories/order_repository_interface.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class OrderService implements OrderServiceInterface {
  /// Order note limit (PlaceForm @Size(max = 200)).
  static const int noteMax = 200;
  static final RegExp _nonDigits = RegExp(r'[^\d]');
  static final RegExp _orderNo = RegExp(r'\b[A-Z]{2}-\d{8}-\d{6}\b');

  final OrderRepositoryInterface orderRepository;
  OrderService({required this.orderRepository});

  /// Points policy: steps of 10 (MIL_004) and at most the balance (MIL_005), so the typed value is floored to 10 and
  /// capped at the balance floored to 10. The policy minimum and the goods cap stay with the backend (pointsError).
  static int normalizePoints(String input, int balance) {
    final n = int.tryParse(input.replaceAll(_nonDigits, '')) ?? 0;
    final cap = balance < 0 ? 0 : balance - balance % 10;
    final stepped = n - n % 10;
    return stepped < 0 ? 0 : (stepped > cap ? cap : stepped);
  }

  /// ORD_014 (an order of this store already waits for payment): its order number is in the message.
  static String? pendingOrderNo(ApiResult<dynamic> result) =>
      result.code == 'ORD_014'
      ? _orderNo.firstMatch(result.message ?? '')?.group(0)
      : null;

  @override
  Future<ApiResult<OrderModel>> place(String storeId, PlaceOrderBody body) =>
      orderRepository.place(storeId, body);

  @override
  Future<ApiResult<IPage<OrderModel>>> getList(int page) =>
      orderRepository.getList(page, AppConstants.pageSize);

  @override
  Future<ApiResult<OrderModel>> get(String orderNo) =>
      orderRepository.get(orderNo);

  @override
  Future<ApiResult<OrderModel>> cancel(String orderNo, {String? reason}) =>
      orderRepository.cancel(orderNo, reason: cancelReason(reason));

  /// Optional free-text cancel reason: trimmed, at most 150 chars (COMMON_001 otherwise), blank → none.
  static String? cancelReason(String? reason) {
    final text = reason?.trim() ?? '';
    if (text.isEmpty) return null;
    return text.length > OrderStatus.cancelReasonMax
        ? text.substring(0, OrderStatus.cancelReasonMax)
        : text;
  }

  @override
  Future<ApiResult<dynamic>> preparePayment(String orderNo) =>
      orderRepository.preparePayment(orderNo);

  @override
  Future<ApiResult<OrderModel>> sandboxPay(
    String orderNo, {
    required bool approve,
  }) => orderRepository.sandboxPay(orderNo, approve ? 'APPROVED' : 'DECLINED');

  @override
  Future<ApiResult<MileageModel>> getMileage() => orderRepository.getMileage();
}
