import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';

abstract class OrderRepositoryInterface {
  Future<ApiResult<OrderModel>> place(String storeId, PlaceOrderBody body);
  Future<ApiResult<IPage<OrderModel>>> getList(int page, int size);
  Future<ApiResult<OrderModel>> get(String orderNo);
  Future<ApiResult<OrderModel>> cancel(String orderNo, {String? reason});

  /// Prepared Smartro card payment (signed form params + moid).
  Future<ApiResult<dynamic>> preparePayment(String orderNo);

  /// Sandbox only: APPROVED | DECLINED.
  Future<ApiResult<OrderModel>> sandboxPay(String orderNo, String outcome);
  Future<ApiResult<MileageModel>> getMileage();
}
