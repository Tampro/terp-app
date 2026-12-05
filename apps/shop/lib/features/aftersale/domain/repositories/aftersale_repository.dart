import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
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

  static AftersaleRequestModel Function(dynamic) _one(AftersaleKind kind) =>
      (d) => d is Map<String, dynamic>
      ? AftersaleRequestModel.fromJson(kind, d)
      : AftersaleRequestModel(kind: kind);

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

  @override
  Future<ApiResult<IPage<AftersaleRequestModel>>> getMine(
    AftersaleKind kind,
    String? status,
    int page,
    int size,
  ) => apiClient.getData(
    kind == AftersaleKind.ret
        ? AppConstants.myReturns
        : AppConstants.myExchanges,
    query: {'status': ?status, 'page': page, 'size': size},
    parse: (d) => AftersaleRequestModel.pageFromJson(kind, d),
  );

  @override
  Future<ApiResult<AftersaleRequestModel>> getOne(
    AftersaleKind kind,
    String number,
  ) => apiClient.getData(
    kind == AftersaleKind.ret
        ? AppConstants.returnRequest(number)
        : AppConstants.exchangeRequest(number),
    parse: _one(kind),
  );

  @override
  Future<ApiResult<AftersaleRequestModel>> cancel(
    AftersaleKind kind,
    String number,
  ) => apiClient.postData(
    kind == AftersaleKind.ret
        ? AppConstants.returnCancel(number)
        : AppConstants.exchangeCancel(number),
    null,
    parse: _one(kind),
  );
}
