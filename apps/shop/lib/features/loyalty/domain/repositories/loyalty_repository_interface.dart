import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';

abstract class LoyaltyRepositoryInterface {
  Future<ApiResult<MyGradeModel>> getMyGrade();
  Future<ApiResult<MileageStatementModel>> getMileage(int page, int size);
}
