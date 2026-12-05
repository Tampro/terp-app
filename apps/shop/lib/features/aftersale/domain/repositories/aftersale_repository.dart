import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/repositories/aftersale_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class AftersaleRepository implements AftersaleRepositoryInterface {
  final ApiClient apiClient;
  AftersaleRepository({required this.apiClient});

  static String _path(AftersaleKind kind, String orderNo) =>
      kind == AftersaleKind.ret
      ? AppConstants.orderReturns(orderNo)
      : AppConstants.orderExchanges(orderNo);

  @override
  Future<ApiResult<List<AftersaleRequestModel>>> getRequests(
    AftersaleKind kind,
    String orderNo,
  ) => apiClient.getData(
    _path(kind, orderNo),
    parse: (d) => AftersaleRequestModel.listFromJson(kind, d),
  );

  @override
  Future<ApiResult<AftersaleRequestModel>> request(
    AftersaleKind kind,
    String orderNo,
    AftersaleRequestBody body,
  ) => apiClient.postData(
    _path(kind, orderNo),
    body.toJson(),
    parse: (d) => d is Map<String, dynamic>
        ? AftersaleRequestModel.fromJson(kind, d)
        : AftersaleRequestModel(kind: kind),
  );
}
