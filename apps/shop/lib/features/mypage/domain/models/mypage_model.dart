import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// `MyPageDtos.ShelfDto`: live shelf data at the asked store. [onSale] false (and the rest null) when the store does
/// not sell the item now. [mainImageUrl] is a signed media link (terp-be #230) that expires; lists reload it.
class ShelfModel {
  final bool onSale;
  final String? name;

  /// Number or decimal string (BigDecimal).
  final Object? salePrice;
  final bool soldOut;
  final String? mainImageId;
  final String? mainImageUrl;

  const ShelfModel({
    this.onSale = false,
    this.name,
    this.salePrice,
    this.soldOut = false,
    this.mainImageId,
    this.mainImageUrl,
  });

  factory ShelfModel.fromJson(Map<String, dynamic> json) => ShelfModel(
    onSale: json['onSale'] == true,
    name: JsonHelper.toStr(json['name']),
    salePrice: json['salePrice'],
    soldOut: json['soldOut'] == true,
    mainImageId: JsonHelper.toStr(json['mainImageId']),
    mainImageUrl: JsonHelper.toStr(json['mainImageUrl']),
  );

  static ShelfModel? maybe(Object? raw) {
    final map = JsonHelper.toMap(raw);
    return map == null ? null : ShelfModel.fromJson(map);
  }

  /// Can go to the cart now (on sale, in stock).
  bool get buyable => onSale && !soldOut;

  /// The card for [CartController.addToCart] (19+ is checked by the backend, which answers with the age check).
  ItemModel toItem(String itemId, {String? fallbackName}) => ItemModel(
    itemId: itemId,
    name: name ?? fallbackName,
    salePrice: salePrice,
    soldOut: !buyable,
    mainImageUrl: mainImageUrl,
  );
}

/// `MyPageDtos.WishDto` of GET …/me/wishlist (newest first).
class WishModel {
  final String? itemId;
  final String? addedAt;

  /// Only when the list was asked with a storeId.
  final ShelfModel? shelf;

  const WishModel({this.itemId, this.addedAt, this.shelf});

  factory WishModel.fromJson(Map<String, dynamic> json) => WishModel(
    itemId: JsonHelper.toStr(json['itemId']),
    addedAt: JsonHelper.toStr(json['addedAt']),
    shelf: ShelfModel.maybe(json['shelf']),
  );

  static IPage<WishModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, WishModel.fromJson)
      : const IPage();
}

/// `MyPageDtos.FrequentDto` of GET …/me/frequent-items: items of paid orders of the last 12 months.
class FrequentItemModel {
  final String? itemId;
  final String? name;

  /// Paid orders that held the item.
  final int times;

  /// Units bought.
  final int quantity;
  final String? lastBoughtAt;
  final ShelfModel? shelf;

  const FrequentItemModel({
    this.itemId,
    this.name,
    this.times = 0,
    this.quantity = 0,
    this.lastBoughtAt,
    this.shelf,
  });

  factory FrequentItemModel.fromJson(Map<String, dynamic> json) =>
      FrequentItemModel(
        itemId: JsonHelper.toStr(json['itemId']),
        name: JsonHelper.toStr(json['name']),
        times: JsonHelper.toInt(json['times']) ?? 0,
        quantity: JsonHelper.toInt(json['quantity']) ?? 0,
        lastBoughtAt: JsonHelper.toStr(json['lastBoughtAt']),
        shelf: ShelfModel.maybe(json['shelf']),
      );

  static IPage<FrequentItemModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, FrequentItemModel.fromJson)
      : const IPage();
}

/// `RestockAlert.EStatus`.
enum RestockStatus {
  waiting('WAITING', 'rs_status_waiting'),
  notified('NOTIFIED', 'rs_status_notified');

  final String apiValue;
  final String labelKey;
  const RestockStatus(this.apiValue, this.labelKey);

  static RestockStatus? parse(Object? v) {
    for (final s in values) {
      if (s.apiValue == v?.toString()) return s;
    }
    return null;
  }
}

/// `MyPageDtos.RestockDto`. NOTIFIED = the item came back in stock at the store (consumed; no push yet).
class RestockAlertModel {
  final String? id;
  final String? itemId;
  final String? itemName;
  final String? storeId;
  final RestockStatus? status;
  final String? requestedAt;
  final String? notifiedAt;

  const RestockAlertModel({
    this.id,
    this.itemId,
    this.itemName,
    this.storeId,
    this.status,
    this.requestedAt,
    this.notifiedAt,
  });

  factory RestockAlertModel.fromJson(Map<String, dynamic> json) =>
      RestockAlertModel(
        id: JsonHelper.toStr(json['id']),
        itemId: JsonHelper.toStr(json['itemId']),
        itemName: JsonHelper.toStr(json['itemName']),
        storeId: JsonHelper.toStr(json['storeId']),
        status: RestockStatus.parse(json['status']),
        requestedAt: JsonHelper.toStr(json['requestedAt']),
        notifiedAt: JsonHelper.toStr(json['notifiedAt']),
      );

  static IPage<RestockAlertModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, RestockAlertModel.fromJson)
      : const IPage();
}

/// `Referral.EStatus`: PENDING until the referred member's first order is delivered, then REWARDED, or CAPPED (no
/// points) when the referrer already got the monthly cap.
enum ReferralStatus {
  pending('PENDING', 'ref_status_pending'),
  rewarded('REWARDED', 'ref_status_rewarded'),
  capped('CAPPED', 'ref_status_capped');

  final String apiValue;
  final String labelKey;
  const ReferralStatus(this.apiValue, this.labelKey);

  static ReferralStatus? parse(Object? v) {
    for (final s in values) {
      if (s.apiValue == v?.toString()) return s;
    }
    return null;
  }
}

/// `MyPageDtos.ReferralEntryDto` (no names).
class ReferralEntryModel {
  final ReferralStatus? status;
  final String? appliedAt;
  final String? settledAt;
  final int rewardPoints;

  const ReferralEntryModel({
    this.status,
    this.appliedAt,
    this.settledAt,
    this.rewardPoints = 0,
  });

  factory ReferralEntryModel.fromJson(Map<String, dynamic> json) =>
      ReferralEntryModel(
        status: ReferralStatus.parse(json['status']),
        appliedAt: JsonHelper.toStr(json['appliedAt']),
        settledAt: JsonHelper.toStr(json['settledAt']),
        rewardPoints: JsonHelper.toInt(json['rewardPoints']) ?? 0,
      );
}

/// `MyPageDtos.ReferralDto` of GET / POST …/me/referral.
class ReferralModel {
  final String? code;
  final bool codeApplied;
  final int rewardPoints;
  final int monthlyCap;
  final int rewardedThisMonth;
  final List<ReferralEntryModel> referrals;

  const ReferralModel({
    this.code,
    this.codeApplied = false,
    this.rewardPoints = 0,
    this.monthlyCap = 0,
    this.rewardedThisMonth = 0,
    this.referrals = const [],
  });

  factory ReferralModel.fromJson(Map<String, dynamic> json) => ReferralModel(
    code: JsonHelper.toStr(json['code']),
    codeApplied: json['codeApplied'] == true,
    rewardPoints: JsonHelper.toInt(json['rewardPoints']) ?? 0,
    monthlyCap: JsonHelper.toInt(json['monthlyCap']) ?? 0,
    rewardedThisMonth: JsonHelper.toInt(json['rewardedThisMonth']) ?? 0,
    referrals: JsonHelper.toList(
      json['referrals'],
      ReferralEntryModel.fromJson,
    ),
  );
}

/// `PrivacyHistoryService.EType`.
enum PrivacyEventType {
  termsAgreed('TERMS_AGREED', 'pv_type_terms_agreed'),
  privacyAgreed('PRIVACY_AGREED', 'pv_type_privacy_agreed'),
  marketingAgreed('MARKETING_AGREED', 'pv_type_marketing_agreed'),
  marketingWithdrawn('MARKETING_WITHDRAWN', 'pv_type_marketing_withdrawn'),
  pushAgreed('PUSH_AGREED', 'pv_type_push_agreed'),
  pushWithdrawn('PUSH_WITHDRAWN', 'pv_type_push_withdrawn'),
  ageVerified('AGE_VERIFIED', 'pv_type_age_verified'),
  left('LEFT', 'pv_type_left'),
  unknown('', 'pv_type_unknown');

  final String apiValue;
  final String labelKey;
  const PrivacyEventType(this.apiValue, this.labelKey);

  static PrivacyEventType parse(Object? v) {
    for (final t in values) {
      if (t != unknown && t.apiValue == v?.toString()) return t;
    }
    return unknown;
  }
}

/// `PrivacyHistoryService.EventDto` of GET …/me/privacy-history (member-service), newest first.
class PrivacyEventModel {
  final PrivacyEventType type;
  final String? membershipId;
  final String? version;

  /// JOIN / APP / WEB / MIGRATION, or null (age check, leaving).
  final ConsentSource? source;
  final String? at;

  const PrivacyEventModel({
    this.type = PrivacyEventType.unknown,
    this.membershipId,
    this.version,
    this.source,
    this.at,
  });

  factory PrivacyEventModel.fromJson(Map<String, dynamic> json) =>
      PrivacyEventModel(
        type: PrivacyEventType.parse(json['type']),
        membershipId: JsonHelper.toStr(json['membershipId']),
        version: JsonHelper.toStr(json['version']),
        source: json['source'] == null
            ? null
            : ConsentSource.parse(json['source']),
        at: JsonHelper.toStr(json['at']),
      );

  static List<PrivacyEventModel> listFromJson(Object? raw) =>
      JsonHelper.toList(raw, PrivacyEventModel.fromJson);
}

/// `MyPageDtos.EReceiptType`.
enum ReceiptType {
  purchase('PURCHASE', 'rc_type_purchase'),
  cancel('CANCEL', 'rc_type_cancel');

  final String apiValue;
  final String labelKey;
  const ReceiptType(this.apiValue, this.labelKey);

  static ReceiptType parse(Object? v) =>
      v?.toString() == 'CANCEL' ? ReceiptType.cancel : ReceiptType.purchase;
}

/// `MyPageDtos.ReceiptLineDto`.
class ReceiptLineModel {
  final String? itemId;
  final String? name;
  final num unitPrice;
  final int quantity;
  final num amount;
  final num promoDiscount;

  const ReceiptLineModel({
    this.itemId,
    this.name,
    this.unitPrice = 0,
    this.quantity = 0,
    this.amount = 0,
    this.promoDiscount = 0,
  });

  factory ReceiptLineModel.fromJson(Map<String, dynamic> json) =>
      ReceiptLineModel(
        itemId: JsonHelper.toStr(json['itemId']),
        name: JsonHelper.toStr(json['name']),
        unitPrice: JsonHelper.toNum(json['unitPrice']) ?? 0,
        quantity: JsonHelper.toInt(json['quantity']) ?? 0,
        amount: JsonHelper.toNum(json['amount']) ?? 0,
        promoDiscount: JsonHelper.toNum(json['promoDiscount']) ?? 0,
      );
}

/// `MyPageDtos.ReceiptDto` of GET /v1/shop/{slug}/orders/{orderNo}/receipt. paidAmount = total − adjustedAmount
/// (items removed before pick-up). No address, phone or e-mail.
class ReceiptModel {
  final ReceiptType type;
  final String? orderNo;
  final String? storeName;
  final String? orderedAt;
  final String? paidAt;
  final String? refundedAt;
  final List<ReceiptLineModel> lines;
  final num subtotal;
  final num promoDiscount;
  final num couponDiscount;
  final int pointsUsed;
  final num deliveryFee;
  final num bagFee;
  final num total;
  final num adjustedAmount;
  final num paidAmount;
  final String? issuedAt;

  const ReceiptModel({
    this.type = ReceiptType.purchase,
    this.orderNo,
    this.storeName,
    this.orderedAt,
    this.paidAt,
    this.refundedAt,
    this.lines = const [],
    this.subtotal = 0,
    this.promoDiscount = 0,
    this.couponDiscount = 0,
    this.pointsUsed = 0,
    this.deliveryFee = 0,
    this.bagFee = 0,
    this.total = 0,
    this.adjustedAmount = 0,
    this.paidAmount = 0,
    this.issuedAt,
  });

  factory ReceiptModel.fromJson(Map<String, dynamic> json) => ReceiptModel(
    type: ReceiptType.parse(json['type']),
    orderNo: JsonHelper.toStr(json['orderNo']),
    storeName: JsonHelper.toStr(json['storeName']),
    orderedAt: JsonHelper.toStr(json['orderedAt']),
    paidAt: JsonHelper.toStr(json['paidAt']),
    refundedAt: JsonHelper.toStr(json['refundedAt']),
    lines: JsonHelper.toList(json['lines'], ReceiptLineModel.fromJson),
    subtotal: JsonHelper.toNum(json['subtotal']) ?? 0,
    promoDiscount: JsonHelper.toNum(json['promoDiscount']) ?? 0,
    couponDiscount: JsonHelper.toNum(json['couponDiscount']) ?? 0,
    pointsUsed: JsonHelper.toInt(json['pointsUsed']) ?? 0,
    deliveryFee: JsonHelper.toNum(json['deliveryFee']) ?? 0,
    bagFee: JsonHelper.toNum(json['bagFee']) ?? 0,
    total: JsonHelper.toNum(json['total']) ?? 0,
    adjustedAmount: JsonHelper.toNum(json['adjustedAmount']) ?? 0,
    paidAmount: JsonHelper.toNum(json['paidAmount']) ?? 0,
    issuedAt: JsonHelper.toStr(json['issuedAt']),
  );

  bool get isCancel => type == ReceiptType.cancel;
}

/// One row of the receipt's totals block: [amount] is signed (discounts negative).
class ReceiptRow {
  final String labelKey;
  final num amount;
  final bool emphasis;
  const ReceiptRow(this.labelKey, this.amount, {this.emphasis = false});
}
