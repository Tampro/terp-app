import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/repositories/order_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class OrderRepository implements OrderRepositoryInterface {
  final ApiClient apiClient;
  OrderRepository({required this.apiClient});

  static OrderModel _order(dynamic d) =>
      d is Map<String, dynamic> ? OrderModel.fromJson(d) : const OrderModel();

  @override
  Future<ApiResult<OrderModel>> place(String storeId, PlaceOrderBody body) =>
      apiClient.postData(
        AppConstants.placeOrder(storeId),
        body.toJson(),
        parse: _order,
      );

  @override
  Future<ApiResult<IPage<OrderModel>>> getList(int page, int size) =>
      apiClient.getData(
        AppConstants.orders,
        query: {'page': page, 'size': size},
        parse: OrderModel.pageFromJson,
      );

  @override
  Future<ApiResult<OrderModel>> get(String orderNo) =>
      apiClient.getData(AppConstants.order(orderNo), parse: _order);

  @override
  Future<ApiResult<OrderModel>> cancel(String orderNo, {String? reason}) =>
      apiClient.postData(
        AppConstants.orderCancel(orderNo),
        reason == null ? null : {'reason': reason},
        parse: _order,
      );

  @override
  Future<ApiResult<dynamic>> preparePayment(String orderNo) => apiClient
      .postData(AppConstants.orderPayments(orderNo), {'method': 'CARD'});

  @override
  Future<ApiResult<OrderModel>> sandboxPay(String orderNo, String outcome) =>
      apiClient.postData(AppConstants.orderSandboxPay(orderNo), {
        'outcome': outcome,
      }, parse: _order);

  @override
  Future<ApiResult<MileageModel>> getMileage() => apiClient.getData(
    AppConstants.mileage,
    query: {'page': 0, 'size': 1},
    parse: (d) => d is Map<String, dynamic>
        ? MileageModel.fromJson(d)
        : const MileageModel(),
  );
}
