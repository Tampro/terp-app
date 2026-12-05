import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/address/domain/repositories/address_repository_interface.dart';
import 'package:homeplus_express/features/address/domain/services/address_service_interface.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';

class AddressService implements AddressServiceInterface {
  /// MEM_008 beyond this.
  static const int maxAddresses = 10;
  static final RegExp _phoneIgnored = RegExp(r'[\s-]');
  static final RegExp _phone = RegExp(r'^\d{9,11}$');
  static final RegExp _postcode = RegExp(r'^\d{5}$');

  final AddressRepositoryInterface addressRepository;
  final LocationProviderInterface locationProvider;
  AddressService({
    required this.addressRepository,
    required this.locationProvider,
  });

  @override
  Future<ApiResult<List<AddressModel>>> getList() =>
      addressRepository.getList();

  @override
  Future<ApiResult<AddressModel>> save(String? id, AddressDraft draft) =>
      id == null
      ? addressRepository.add(draft.toJson())
      : addressRepository.update(id, draft.toJson());

  @override
  Future<ApiResult<dynamic>> delete(String id) => addressRepository.delete(id);

  @override
  Future<ApiResult<dynamic>> makeDefault(String id) =>
      addressRepository.makeDefault(id);

  /// The backend form's limits (member-service AddressForm): label ≤ 30, recipient ≤ 50, phone 9–11 digits ('-' and
  /// spaces ignored), postcode 5 digits, address1 ≤ 200, address2 / note ≤ 200, position required.
  @override
  Map<AddressField, String> validate(AddressDraft d) {
    final p = <AddressField, String>{};
    void need(AddressField f, String v, int max) {
      if (v.trim().isEmpty) {
        p[f] = 'common_required';
      } else if (v.trim().length > max) {
        p[f] = 'addr_too_long';
      }
    }

    need(AddressField.label, d.label, 30);
    need(AddressField.recipientName, d.recipientName, 50);
    need(AddressField.address1, d.address1, 200);
    final digits = d.phone.replaceAll(_phoneIgnored, '');
    if (digits.isEmpty) {
      p[AddressField.phone] = 'common_required';
    } else if (!_phone.hasMatch(digits)) {
      p[AddressField.phone] = 'addr_bad_phone';
    }
    final postcode = d.postcode.trim();
    if (postcode.isEmpty) {
      p[AddressField.postcode] = 'common_required';
    } else if (!_postcode.hasMatch(postcode)) {
      p[AddressField.postcode] = 'addr_bad_postcode';
    }
    if (d.address2.trim().length > 200) {
      p[AddressField.address2] = 'addr_too_long';
    }
    if (d.deliveryNote.trim().length > 200) {
      p[AddressField.deliveryNote] = 'addr_too_long';
    }
    if (d.lat == null || d.lon == null) {
      p[AddressField.position] = 'addr_no_position';
    }
    return p;
  }

  @override
  Future<PositionResult> currentPosition() =>
      locationProvider.currentPosition();
}
