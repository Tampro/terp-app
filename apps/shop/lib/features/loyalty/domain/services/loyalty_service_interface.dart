import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';

abstract class LoyaltyServiceInterface {
  int get pageSize;
  Future<ApiResult<MyGradeModel>> getMyGrade();

  /// One page (zero-based) of the statement: balance + that page of the history.
  Future<ApiResult<MileageStatementModel>> getStatement(int page);
}
