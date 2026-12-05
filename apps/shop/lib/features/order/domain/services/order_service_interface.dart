import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';

abstract class OrderServiceInterface {
  Future<ApiResult<OrderModel>> place(String storeId, PlaceOrderBody body);
  Future<ApiResult<IPage<OrderModel>>> getList(int page);
  Future<ApiResult<OrderModel>> get(String orderNo);
  Future<ApiResult<OrderModel>> cancel(String orderNo, {String? reason});
  Future<ApiResult<dynamic>> preparePayment(String orderNo);
  Future<ApiResult<OrderModel>> sandboxPay(
    String orderNo, {
    required bool approve,
  });
  Future<ApiResult<MileageModel>> getMileage();
}
