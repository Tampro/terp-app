import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';

abstract class HomeServiceInterface {
  Future<ApiResult<HomeModel>> getHome({String? storeId});
}
