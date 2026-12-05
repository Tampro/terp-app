import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/address/domain/repositories/address_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class AddressRepository implements AddressRepositoryInterface {
  final ApiClient apiClient;
  AddressRepository({required this.apiClient});

  static AddressModel _one(dynamic d) => d is Map<String, dynamic>
      ? AddressModel.fromJson(d)
      : const AddressModel();

  @override
  Future<ApiResult<List<AddressModel>>> getList() => apiClient.getData(
    AppConstants.addresses,
    parse: AddressModel.listFromJson,
  );

  @override
  Future<ApiResult<AddressModel>> add(Map<String, dynamic> body) =>
      apiClient.postData(AppConstants.addresses, body, parse: _one);

  @override
  Future<ApiResult<AddressModel>> update(
    String id,
    Map<String, dynamic> body,
  ) => apiClient.putData(AppConstants.address(id), body, parse: _one);

  @override
  Future<ApiResult<dynamic>> delete(String id) =>
      apiClient.deleteData(AppConstants.address(id));

  @override
  Future<ApiResult<dynamic>> makeDefault(String id) =>
      apiClient.putData(AppConstants.addressDefault(id), null);
}
