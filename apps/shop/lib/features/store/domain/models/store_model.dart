import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';

/// Store of the shop (`PublicStoreDto`); money fields are numbers or decimal strings.
class StoreModel {
  final String? id;
  final String? code;
  final String? name;
  final String? address;
  final String? phone;
  final String? orderStart;
  final String? orderEnd;
  final Object? deliveryFee;
  final Object? freeDeliveryThreshold;
  final Object? minOrderAmount;

  const StoreModel({
    this.id,
    this.code,
    this.name,
    this.address,
    this.phone,
    this.orderStart,
    this.orderEnd,
    this.deliveryFee,
    this.freeDeliveryThreshold,
    this.minOrderAmount,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) => StoreModel(
    id: json['id']?.toString(),
    code: json['code']?.toString(),
    name: json['name']?.toString(),
    address: json['address']?.toString(),
    phone: json['phone']?.toString(),
    orderStart: json['orderStart']?.toString(),
    orderEnd: json['orderEnd']?.toString(),
    deliveryFee: json['deliveryFee'],
    freeDeliveryThreshold: json['freeDeliveryThreshold'],
    minOrderAmount: json['minOrderAmount'],
  );
}

/// `GET pub('/resolve')`: the delivering store; a closed store is still returned with orderableNow=false.
class ResolveModel {
  final StoreModel? store;
  final bool orderableNow;
  final String? opensAt;

  /// The store's pause (G-07), null from a backend before P10.
  final PauseModel? pause;

  const ResolveModel({
    this.store,
    this.orderableNow = true,
    this.opensAt,
    this.pause,
  });

  factory ResolveModel.fromJson(Map<String, dynamic> json) {
    final store = json['store'];
    return ResolveModel(
      store: store is Map<String, dynamic> ? StoreModel.fromJson(store) : null,
      orderableNow: json['orderableNow'] != false,
      opensAt: json['opensAt']?.toString(),
      pause: PauseModel.tryParse(json['pause']),
    );
  }
}

/// The store the customer shops from, kept on the device (not a secret).
class SelectedStoreModel {
  final String id;
  final String? name;
  final bool orderableNow;
  final String? opensAt;

  /// location | address
  final String source;

  const SelectedStoreModel({
    required this.id,
    this.name,
    this.orderableNow = true,
    this.opensAt,
    this.source = 'location',
  });

  String get displayName => (name == null || name!.isEmpty) ? id : name!;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'orderableNow': orderableNow,
    'opensAt': opensAt,
    'source': source,
  };

  static SelectedStoreModel? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    return SelectedStoreModel(
      id: id,
      name: raw['name']?.toString(),
      orderableNow: raw['orderableNow'] != false,
      opensAt: raw['opensAt']?.toString(),
      source: raw['source']?.toString() ?? 'location',
    );
  }
}

/// One-shot position; [denied] = permission refused, [unavailable] = no fix / location off.
class PositionResult {
  final double? lat;
  final double? lon;
  final bool denied;

  const PositionResult(this.lat, this.lon) : denied = false;
  const PositionResult.denied() : lat = null, lon = null, denied = true;
  const PositionResult.unavailable() : lat = null, lon = null, denied = false;

  bool get hasFix => lat != null && lon != null;
}
