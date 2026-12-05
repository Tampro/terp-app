import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';

abstract class AddressServiceInterface {
  Future<ApiResult<List<AddressModel>>> getList();

  /// Adds when [id] is null, else updates.
  Future<ApiResult<AddressModel>> save(String? id, AddressDraft draft);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<dynamic>> makeDefault(String id);

  /// First problem per field as a translation key; empty = valid.
  Map<AddressField, String> validate(AddressDraft draft);

  /// The phone's position once (for the address's lat / lon).
  Future<PositionResult> currentPosition();
}
