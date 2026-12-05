import 'package:homeplus_express/common/models/api_result.dart';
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
}
