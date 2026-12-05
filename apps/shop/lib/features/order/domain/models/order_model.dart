import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// One ordered item (order-service OrderDtos.LineDto).
class OrderLineModel {
  final String? itemId;
  final String? name;
  final String? sku;
  final Object? unitPrice;
  final int quantity;
  final Object? lineTotal;

  /// Units Back Office removed before pick-up (refunded).
  final int cancelledQuantity;
  final Object? promoDiscount;

  const OrderLineModel({
    this.itemId,
    this.name,
    this.sku,
    this.unitPrice,
    this.quantity = 0,
    this.lineTotal,
    this.cancelledQuantity = 0,
    this.promoDiscount,
  });

  factory OrderLineModel.fromJson(Map<String, dynamic> json) => OrderLineModel(
    itemId: JsonHelper.toStr(json['itemId']),
    name: JsonHelper.toStr(json['name']),
    sku: JsonHelper.toStr(json['sku']),
    unitPrice: json['unitPrice'],
    quantity: JsonHelper.toInt(json['quantity']) ?? 0,
    lineTotal: json['lineTotal'],
    cancelledQuantity: JsonHelper.toInt(json['cancelledQuantity']) ?? 0,
    promoDiscount: json['promoDiscount'],
  );
}

/// An order as its customer sees it (order-service OrderDtos.OrderDto; Back Office-only fields are left out).
class OrderModel {
  final String? id;
  final String? orderNo;

  /// PENDING_PAYMENT, PAID, PAYMENT_FAILED, CANCELLED, EXPIRED, REFUNDED
  final String? status;
  final String? failureReason;
  final String? storeId;
  final String? storeName;
  final String? substitution;
  final List<OrderLineModel> lines;
  final Object? subtotal;
  final Object? deliveryFee;
  final Object? bagFee;
  final Object? total;
  final String? recipientName;
  final String? phone;
  final String? postcode;
  final String? address1;
  final String? address2;
  final String? deliveryNote;
  final String? note;
  final String? createdDate;
  final String? paidAt;
  final String? cancelledAt;

  /// READY, ASSIGNED, PICKED_UP, DELIVERED, CANCELLED; null before payment.
  final String? deliveryStatus;
  final String? deliveryStatusAt;
  final Object? discount;
  final int pointsUsed;
  final String? refundedAt;
  final Object? adjustedAmount;
  final Object? promoDiscount;
  final String? customerCouponId;

  const OrderModel({
    this.id,
    this.orderNo,
    this.status,
    this.failureReason,
    this.storeId,
    this.storeName,
    this.substitution,
    this.lines = const [],
    this.subtotal,
    this.deliveryFee,
    this.bagFee,
    this.total,
    this.recipientName,
    this.phone,
    this.postcode,
    this.address1,
    this.address2,
    this.deliveryNote,
    this.note,
    this.createdDate,
    this.paidAt,
    this.cancelledAt,
    this.deliveryStatus,
    this.deliveryStatusAt,
    this.discount,
    this.pointsUsed = 0,
    this.refundedAt,
    this.adjustedAmount,
    this.promoDiscount,
    this.customerCouponId,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: JsonHelper.toStr(json['id']),
    orderNo: JsonHelper.toStr(json['orderNo']),
    status: JsonHelper.toStr(json['status']),
    failureReason: JsonHelper.toStr(json['failureReason']),
    storeId: JsonHelper.toStr(json['storeId']),
    storeName: JsonHelper.toStr(json['storeName']),
    substitution: JsonHelper.toStr(json['substitution']),
    lines: JsonHelper.toList(json['lines'], OrderLineModel.fromJson),
    subtotal: json['subtotal'],
    deliveryFee: json['deliveryFee'],
    bagFee: json['bagFee'],
    total: json['total'],
    recipientName: JsonHelper.toStr(json['recipientName']),
    phone: JsonHelper.toStr(json['phone']),
    postcode: JsonHelper.toStr(json['postcode']),
    address1: JsonHelper.toStr(json['address1']),
    address2: JsonHelper.toStr(json['address2']),
    deliveryNote: JsonHelper.toStr(json['deliveryNote']),
    note: JsonHelper.toStr(json['note']),
    createdDate: JsonHelper.toStr(json['createdDate']),
    paidAt: JsonHelper.toStr(json['paidAt']),
    cancelledAt: JsonHelper.toStr(json['cancelledAt']),
    deliveryStatus: JsonHelper.toStr(json['deliveryStatus']),
    deliveryStatusAt: JsonHelper.toStr(json['deliveryStatusAt']),
    discount: json['discount'],
    pointsUsed: JsonHelper.toInt(json['pointsUsed']) ?? 0,
    refundedAt: JsonHelper.toStr(json['refundedAt']),
    adjustedAmount: json['adjustedAmount'],
    promoDiscount: json['promoDiscount'],
    customerCouponId: JsonHelper.toStr(json['customerCouponId']),
  );

  static IPage<OrderModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, OrderModel.fromJson)
      : const IPage();
}

/// Substitution choice when an item is missing (ESubstitution).
enum Substitution { allow, deny }

/// POST `shop('/stores/{storeId}/orders')` (OrderDtos.PlaceForm). Never carries the removed coupon-code field: the backend refuses it
/// (CPN_018); a coupon is one of my wallet entries (walletCouponId).
class PlaceOrderBody {
  final String addressId;
  final Substitution substitution;
  final String? note;
  final int? usePoints;
  final String? walletCouponId;

  const PlaceOrderBody({
    required this.addressId,
    required this.substitution,
    this.note,
    this.usePoints,
    this.walletCouponId,
  });

  Map<String, dynamic> toJson() {
    final n = note?.trim();
    return {
      'addressId': JsonHelper.idToJson(addressId),
      'substitution': substitution == Substitution.allow ? 'ALLOW' : 'DENY',
      'note': n == null || n.isEmpty ? null : n,
      'usePoints': usePoints != null && usePoints! > 0 ? usePoints : null,
      'walletCouponId': JsonHelper.idToJson(walletCouponId),
    };
  }
}

/// GET `shop('/mileage')` (MileageDtos.AccountDto): only the balance is used here.
class MileageModel {
  final int balance;
  final int expiringSoon;
  const MileageModel({this.balance = 0, this.expiringSoon = 0});

  factory MileageModel.fromJson(Map<String, dynamic> json) => MileageModel(
    balance: JsonHelper.toInt(json['balance']) ?? 0,
    expiringSoon: JsonHelper.toInt(json['expiringSoon']) ?? 0,
  );
}
