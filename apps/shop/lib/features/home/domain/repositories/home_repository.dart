import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/features/home/domain/repositories/home_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class HomeRepository implements HomeRepositoryInterface {
  final ApiClient apiClient;
  HomeRepository({required this.apiClient});

  @override
  Future<ApiResult<HomeModel>> getHome({String? storeId}) => apiClient.getData(
    AppConstants.home,
    query: {'storeId': storeId},
    auth: false,
    parse: (d) => HomeModel.fromJson(d as Map<String, dynamic>),
  );
}
