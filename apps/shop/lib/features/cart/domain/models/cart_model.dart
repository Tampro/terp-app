import 'package:homeplus_express/helper/json_helper.dart';

/// One cart line (order-service CartService.LineDto). A line no longer on sale is available=false and left out of the
/// totals; promo* describe the item's running N+1 program.
class CartLineModel {
  final String? itemId;
  final String? name;
  final Object? salePrice;
  final int quantity;
  final Object? lineTotal;
  final int? purchaseLimitQty;
  final bool soldOut;
  final bool available;
  final String? promoId;
  final String? promoName;

  /// N of N+1 (2 = 2+1).
  final int? buyQty;
  final Object? promoDiscount;

  const CartLineModel({
    this.itemId,
    this.name,
    this.salePrice,
    this.quantity = 1,
    this.lineTotal,
    this.purchaseLimitQty,
    this.soldOut = false,
    this.available = true,
    this.promoId,
    this.promoName,
    this.buyQty,
    this.promoDiscount,
  });

  /// Can be bought now (counts in the totals).
  bool get isBuyable => available && !soldOut;

  factory CartLineModel.fromJson(Map<String, dynamic> json) => CartLineModel(
    itemId: JsonHelper.toStr(json['itemId']),
    name: JsonHelper.toStr(json['name']),
    salePrice: json['salePrice'],
    quantity: JsonHelper.toInt(json['quantity']) ?? 1,
    lineTotal: json['lineTotal'],
    purchaseLimitQty: JsonHelper.toInt(json['purchaseLimitQty']),
    soldOut: json['soldOut'] == true,
    available: json['available'] != false,
    promoId: JsonHelper.toStr(json['promoId']),
    promoName: JsonHelper.toStr(json['promoName']),
    buyQty: JsonHelper.toInt(json['buyQty']),
    promoDiscount: json['promoDiscount'],
  );
}

/// A usable wallet coupon with its discount on this cart (CartService.UsableCouponDto); [error] = CPN_007/009/012.
class UsableCouponModel {
  final String? walletCouponId;
  final String? couponId;
  final String? name;

  /// PERCENT | AMOUNT
  final String? type;
  final Object? value;
  final Object? maxDiscount;
  final Object? minSubtotal;
  final String? validUntil;
  final int? daysLeft;
  final Object? discount;
  final String? error;

  const UsableCouponModel({
    this.walletCouponId,
    this.couponId,
    this.name,
    this.type,
    this.value,
    this.maxDiscount,
    this.minSubtotal,
    this.validUntil,
    this.daysLeft,
    this.discount,
    this.error,
  });

  bool get applies => error == null;

  factory UsableCouponModel.fromJson(Map<String, dynamic> json) =>
      UsableCouponModel(
        walletCouponId: JsonHelper.toStr(json['walletCouponId']),
        couponId: JsonHelper.toStr(json['couponId']),
        name: JsonHelper.toStr(json['name']),
        type: JsonHelper.toStr(json['type']),
        value: json['value'],
        maxDiscount: json['maxDiscount'],
        minSubtotal: json['minSubtotal'],
        validUntil: JsonHelper.toStr(json['validUntil']),
        daysLeft: JsonHelper.toInt(json['daysLeft']),
        discount: json['discount'],
        error: JsonHelper.toStr(json['error']),
      );
}

/// The whole cart of one store, priced live (CartService.CartDto). Every cart call answers with it.
/// total = subtotal − promoDiscount − discount − pointsUsed + deliveryFee + bagFee.
class CartModel {
  final String? storeId;
  final List<CartLineModel> lines;
  final Object? subtotal;
  final Object? deliveryFee;
  final Object? bagFee;
  final bool bagRequested;
  final Object? total;
  final Object? minOrderAmount;
  final bool minimumReached;
  final Object? freeDeliveryThreshold;
  final bool orderableNow;
  final String? opensAt;
  final Object? discount;
  final String? couponError;
  final Object? pointsUsed;
  final String? pointsError;
  final Object? promoDiscount;
  final String? walletCouponId;
  final List<UsableCouponModel> coupons;

  /// Store paused for new orders (G-07): increases and checkout answer ORD_032.
  final bool paused;
  final String? pauseMessage;

  /// When the pause ends; null = until resumed.
  final String? resumeAt;

  /// Shop under maintenance (AP-07): increases and checkout answer ORD_033.
  final bool maintenance;
  final String? maintenanceMessage;

  const CartModel({
    this.storeId,
    this.lines = const [],
    this.subtotal,
    this.deliveryFee,
    this.bagFee,
    this.bagRequested = false,
    this.total,
    this.minOrderAmount,
    this.minimumReached = true,
    this.freeDeliveryThreshold,
    this.orderableNow = true,
    this.opensAt,
    this.discount,
    this.couponError,
    this.pointsUsed,
    this.pointsError,
    this.promoDiscount,
    this.walletCouponId,
    this.coupons = const [],
    this.paused = false,
    this.pauseMessage,
    this.resumeAt,
    this.maintenance = false,
    this.maintenanceMessage,
  });

  /// Increases and checkout are refused; lowering a quantity and removing a line stay possible.
  bool get ordersBlocked => paused || maintenance;

  bool get isEmpty => lines.isEmpty;
  bool get hasBuyable => lines.any((l) => l.isBuyable);

  /// The order button: something to buy, minimum reached, store open, neither paused nor under maintenance.
  bool get canCheckout =>
      hasBuyable && minimumReached && orderableNow && !ordersBlocked;

  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);

  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
    storeId: JsonHelper.toStr(json['storeId']),
    lines: JsonHelper.toList(json['lines'], CartLineModel.fromJson),
    subtotal: json['subtotal'],
    deliveryFee: json['deliveryFee'],
    bagFee: json['bagFee'],
    bagRequested: json['bagRequested'] == true,
    total: json['total'],
    minOrderAmount: json['minOrderAmount'],
    minimumReached: json['minimumReached'] != false,
    freeDeliveryThreshold: json['freeDeliveryThreshold'],
    orderableNow: json['orderableNow'] != false,
    opensAt: JsonHelper.toStr(json['opensAt']),
    discount: json['discount'],
    couponError: JsonHelper.toStr(json['couponError']),
    pointsUsed: json['pointsUsed'],
    pointsError: JsonHelper.toStr(json['pointsError']),
    promoDiscount: json['promoDiscount'],
    walletCouponId: JsonHelper.toStr(json['walletCouponId']),
    coupons: JsonHelper.toList(json['coupons'], UsableCouponModel.fromJson),
    paused: json['paused'] == true,
    pauseMessage: JsonHelper.toStr(json['pauseMessage']),
    resumeAt: JsonHelper.toStr(json['resumeAt']),
    maintenance: json['maintenance'] == true,
    maintenanceMessage: JsonHelper.toStr(json['maintenanceMessage']),
  );
}

/// A running N+1 program of the store (StorefrontPlusOne RunningDto).
class PlusOneModel {
  final String? id;
  final String? name;
  final int buyQty;
  final String? endsAt;
  final List<String> itemIds;

  const PlusOneModel({
    this.id,
    this.name,
    this.buyQty = 0,
    this.endsAt,
    this.itemIds = const [],
  });

  factory PlusOneModel.fromJson(Map<String, dynamic> json) {
    final ids = json['itemIds'];
    return PlusOneModel(
      id: JsonHelper.toStr(json['id']),
      name: JsonHelper.toStr(json['name']),
      buyQty: JsonHelper.toInt(json['buyQty']) ?? 0,
      endsAt: JsonHelper.toStr(json['endsAt']),
      itemIds: ids is List ? ids.map((e) => e.toString()).toList() : const [],
    );
  }

  static List<PlusOneModel> listFromJson(Object? raw) =>
      JsonHelper.toList(raw, PlusOneModel.fromJson);
}
