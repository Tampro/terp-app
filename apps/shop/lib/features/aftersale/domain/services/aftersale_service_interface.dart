import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';

abstract class AftersaleServiceInterface {
  /// Returns and exchanges of the order, newest first.
  Future<ApiResult<List<AftersaleRequestModel>>> getRequests(String orderNo);

  /// Checked first (see [AftersaleService.problem]); a refusal comes back as COMMON_001 with the i18n key in message.
  Future<ApiResult<AftersaleRequestModel>> request(
    AftersaleKind kind,
    String orderNo,
    AftersaleRequestBody body,
  );

  /// My returns or exchanges across orders (page size [AppConstants.pageSize]); [status] null = all.
  Future<ApiResult<IPage<AftersaleRequestModel>>> getMine(
    AftersaleKind kind,
    int page, {
    String? status,
  });
  Future<ApiResult<AftersaleRequestModel>> getOne(
    AftersaleKind kind,
    String number,
  );

  /// Withdraw a REQUESTED request; anything else is refused in the app (as RET_009 / EXC_008 would be).
  Future<ApiResult<AftersaleRequestModel>> cancel(
    AftersaleRequestModel request,
  );
}
