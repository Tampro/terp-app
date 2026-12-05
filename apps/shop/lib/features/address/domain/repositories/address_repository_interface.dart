import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';

abstract class AddressRepositoryInterface {
  Future<ApiResult<List<AddressModel>>> getList();
  Future<ApiResult<AddressModel>> add(Map<String, dynamic> body);
  Future<ApiResult<AddressModel>> update(String id, Map<String, dynamic> body);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<dynamic>> makeDefault(String id);
}
