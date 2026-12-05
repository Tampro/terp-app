import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';

abstract class AftersaleRepositoryInterface {
  Future<ApiResult<List<AftersaleRequestModel>>> getRequests(
    AftersaleKind kind,
    String orderNo,
  );
  Future<ApiResult<AftersaleRequestModel>> request(
    AftersaleKind kind,
    String orderNo,
    AftersaleRequestBody body,
  );
}
