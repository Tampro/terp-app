import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/domain/repositories/loyalty_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class LoyaltyRepository implements LoyaltyRepositoryInterface {
  final ApiClient apiClient;
  LoyaltyRepository({required this.apiClient});

  @override
  Future<ApiResult<MyGradeModel>> getMyGrade() => apiClient.getData(
    AppConstants.myGrade,
    parse: (d) => d is Map<String, dynamic>
        ? MyGradeModel.fromJson(d)
        : const MyGradeModel(),
  );

  @override
  Future<ApiResult<MileageStatementModel>> getMileage(int page, int size) =>
      apiClient.getData(
        AppConstants.mileage,
        query: {'page': page, 'size': size},
        parse: (d) => d is Map<String, dynamic>
            ? MileageStatementModel.fromJson(d)
            : const MileageStatementModel(),
      );
}
