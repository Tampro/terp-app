import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';

/// Shaped like member-service AddressService.AddressDto.
const Map<String, dynamic> addressFixture = {
  'id': '12',
  'label': '집',
  'recipientName': '홍길동',
  'phone': '010-1234-5678',
  'postcode': '08502',
  'address1': '서울 금천구 가산로 106',
  'address2': '101-1203',
  'lat': '37.4752',
  'lon': 126.894,
  'deliveryNote': null,
  'isDefault': true,
  'servingStore': {
    'id': '7',
    'name': '가산점',
    'orderableNow': false,
    'opensAt': '2026-12-06T00:00:00Z',
  },
};

void main() {
  test('AddressDto → address with its serving store', () {
    final a = AddressModel.fromJson(addressFixture);
    expect(a.id, '12');
    expect(a.lat, 37.4752);
    expect(a.lon, 126.894);
    expect(a.isDefault, isTrue);
    expect(a.fullAddress, '서울 금천구 가산로 106 101-1203');

    final store = a.toSelectedStore()!;
    expect(store.id, '7');
    expect(store.name, '가산점');
    expect(store.orderableNow, isFalse);
    expect(store.opensAt, '2026-12-06T00:00:00Z');
    expect(store.source, 'address');
  });

  test('no serving store → nothing to select', () {
    final a = AddressModel.fromJson({...addressFixture, 'servingStore': null});
    expect(a.servingStore, isNull);
    expect(a.toSelectedStore(), isNull);
  });

  test('draft → AddressForm body (trimmed, optional fields null)', () {
    final draft = AddressDraft.of(AddressModel.fromJson(addressFixture))
      ..label = ' 회사 '
      ..address2 = '  ';
    final json = draft.toJson();
    expect(json['label'], '회사');
    expect(json['address2'], isNull);
    expect(json['deliveryNote'], isNull);
    expect(json['lat'], 37.4752);
    expect(json['isDefault'], isTrue);
  });
}
