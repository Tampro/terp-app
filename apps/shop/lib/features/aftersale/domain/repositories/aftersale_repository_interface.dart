import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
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

  /// All my returns or exchanges in the shop, newest first; [status] null = all.
  Future<ApiResult<IPage<AftersaleRequestModel>>> getMine(
    AftersaleKind kind,
    String? status,
    int page,
    int size,
  );
  Future<ApiResult<AftersaleRequestModel>> getOne(
    AftersaleKind kind,
    String number,
  );
  Future<ApiResult<AftersaleRequestModel>> cancel(
    AftersaleKind kind,
    String number,
  );
}
