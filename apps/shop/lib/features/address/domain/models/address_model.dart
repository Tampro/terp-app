import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// The store that delivers to an address (member-service StorefrontClient.ServingStore).
class ServingStoreModel {
  final String? id;
  final String? name;
  final bool orderableNow;
  final String? opensAt;

  const ServingStoreModel({
    this.id,
    this.name,
    this.orderableNow = true,
    this.opensAt,
  });

  factory ServingStoreModel.fromJson(Map<String, dynamic> json) =>
      ServingStoreModel(
        id: JsonHelper.toStr(json['id']),
        name: JsonHelper.toStr(json['name']),
        orderableNow: json['orderableNow'] != false,
        opensAt: JsonHelper.toStr(json['opensAt']),
      );
}

/// A saved delivery address (member-service AddressService.AddressDto). [servingStore] null = no store delivers there.
class AddressModel {
  final String? id;
  final String? label;
  final String? recipientName;
  final String? phone;
  final String? postcode;
  final String? address1;
  final String? address2;
  final double? lat;
  final double? lon;
  final String? deliveryNote;
  final bool isDefault;
  final ServingStoreModel? servingStore;

  const AddressModel({
    this.id,
    this.label,
    this.recipientName,
    this.phone,
    this.postcode,
    this.address1,
    this.address2,
    this.lat,
    this.lon,
    this.deliveryNote,
    this.isDefault = false,
    this.servingStore,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    final serving = JsonHelper.toMap(json['servingStore']);
    return AddressModel(
      id: JsonHelper.toStr(json['id']),
      label: JsonHelper.toStr(json['label']),
      recipientName: JsonHelper.toStr(json['recipientName']),
      phone: JsonHelper.toStr(json['phone']),
      postcode: JsonHelper.toStr(json['postcode']),
      address1: JsonHelper.toStr(json['address1']),
      address2: JsonHelper.toStr(json['address2']),
      lat: JsonHelper.toNum(json['lat'])?.toDouble(),
      lon: JsonHelper.toNum(json['lon'])?.toDouble(),
      deliveryNote: JsonHelper.toStr(json['deliveryNote']),
      isDefault: json['isDefault'] == true,
      servingStore: serving == null
          ? null
          : ServingStoreModel.fromJson(serving),
    );
  }

  static List<AddressModel> listFromJson(Object? raw) =>
      JsonHelper.toList(raw, AddressModel.fromJson);

  String get fullAddress =>
      [address1, address2].where((s) => s != null && s.isNotEmpty).join(' ');

  /// The serving store as the shop's selected store; null when no store delivers here.
  SelectedStoreModel? toSelectedStore() {
    final store = servingStore;
    final id = store?.id;
    if (store == null || id == null || id.isEmpty) return null;
    return SelectedStoreModel(
      id: id,
      name: store.name,
      orderableNow: store.orderableNow,
      opensAt: store.opensAt,
      source: 'address',
    );
  }
}

enum AddressField {
  label,
  recipientName,
  phone,
  postcode,
  address1,
  address2,
  deliveryNote,
  position,
}

/// The address form while typing. There is no address search (JUSO) yet: the fields are typed by hand and the
/// position comes from "use my current location", as in the old app.
class AddressDraft {
  String label;
  String recipientName;
  String phone;
  String postcode;
  String address1;
  String address2;
  String deliveryNote;
  double? lat;
  double? lon;
  bool isDefault;

  AddressDraft({
    this.label = '',
    this.recipientName = '',
    this.phone = '',
    this.postcode = '',
    this.address1 = '',
    this.address2 = '',
    this.deliveryNote = '',
    this.lat,
    this.lon,
    this.isDefault = false,
  });

  factory AddressDraft.of(AddressModel a) => AddressDraft(
    label: a.label ?? '',
    recipientName: a.recipientName ?? '',
    phone: a.phone ?? '',
    postcode: a.postcode ?? '',
    address1: a.address1 ?? '',
    address2: a.address2 ?? '',
    deliveryNote: a.deliveryNote ?? '',
    lat: a.lat,
    lon: a.lon,
    isDefault: a.isDefault,
  );

  /// member-service AddressForm.
  Map<String, dynamic> toJson() {
    String? optional(String v) => v.trim().isEmpty ? null : v.trim();
    return {
      'label': label.trim(),
      'recipientName': recipientName.trim(),
      'phone': phone.trim(),
      'postcode': postcode.trim(),
      'address1': address1.trim(),
      'address2': optional(address2),
      'lat': lat,
      'lon': lon,
      'deliveryNote': optional(deliveryNote),
      'isDefault': isDefault,
    };
  }
}
