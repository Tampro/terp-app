import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/address/domain/repositories/address_repository_interface.dart';
import 'package:homeplus_express/features/address/domain/services/address_service.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';

class _Repo implements AddressRepositoryInterface {
  String? updatedId;
  Map<String, dynamic>? body;

  @override
  Future<ApiResult<List<AddressModel>>> getList() async =>
      const ApiResult(statusCode: 200, data: []);
  @override
  Future<ApiResult<AddressModel>> add(Map<String, dynamic> body) async {
    this.body = body;
    return const ApiResult(statusCode: 200, data: AddressModel());
  }

  @override
  Future<ApiResult<AddressModel>> update(
    String id,
    Map<String, dynamic> body,
  ) async {
    updatedId = id;
    this.body = body;
    return const ApiResult(statusCode: 200, data: AddressModel());
  }

  @override
  Future<ApiResult<dynamic>> delete(String id) async =>
      const ApiResult(statusCode: 200);
  @override
  Future<ApiResult<dynamic>> makeDefault(String id) async =>
      const ApiResult(statusCode: 200);
}

class _Location implements LocationProviderInterface {
  @override
  Future<PositionResult> currentPosition() async =>
      const PositionResult(37.48, 126.89);
}

AddressDraft _valid() => AddressDraft(
  label: '집',
  recipientName: '홍길동',
  phone: '010-1234-5678',
  postcode: '08502',
  address1: '서울 금천구 가산로 106',
  lat: 37.48,
  lon: 126.89,
);

void main() {
  final repo = _Repo();
  final service = AddressService(
    addressRepository: repo,
    locationProvider: _Location(),
  );

  test('a complete draft is valid', () {
    expect(service.validate(_valid()), isEmpty);
  });

  test('required fields and position', () {
    final p = service.validate(AddressDraft());
    expect(p[AddressField.label], 'common_required');
    expect(p[AddressField.recipientName], 'common_required');
    expect(p[AddressField.phone], 'common_required');
    expect(p[AddressField.postcode], 'common_required');
    expect(p[AddressField.address1], 'common_required');
    expect(p[AddressField.position], 'addr_no_position');
    expect(p.containsKey(AddressField.address2), isFalse);
  });

  test('phone 9–11 digits ignoring dashes and spaces; postcode 5 digits', () {
    expect(service.validate(_valid()..phone = '02 123 4567'), isEmpty);
    expect(
      service.validate(_valid()..phone = '010-12')[AddressField.phone],
      'addr_bad_phone',
    );
    expect(
      service.validate(_valid()..phone = '010-1234-56789')[AddressField.phone],
      'addr_bad_phone',
    );
    expect(
      service.validate(_valid()..postcode = '1234')[AddressField.postcode],
      'addr_bad_postcode',
    );
    expect(
      service.validate(_valid()..postcode = '1234a')[AddressField.postcode],
      'addr_bad_postcode',
    );
  });

  test('length limits', () {
    expect(
      service.validate(_valid()..label = 'x' * 31)[AddressField.label],
      'addr_too_long',
    );
    expect(
      service.validate(
        _valid()..recipientName = 'x' * 51,
      )[AddressField.recipientName],
      'addr_too_long',
    );
    expect(
      service.validate(_valid()..address2 = 'x' * 201)[AddressField.address2],
      'addr_too_long',
    );
    expect(
      service.validate(
        _valid()..deliveryNote = 'x' * 201,
      )[AddressField.deliveryNote],
      'addr_too_long',
    );
  });

  test('save adds without id and updates with one', () async {
    await service.save(null, _valid());
    expect(repo.updatedId, isNull);
    expect(repo.body?['postcode'], '08502');
    await service.save('12', _valid());
    expect(repo.updatedId, '12');
  });
}
