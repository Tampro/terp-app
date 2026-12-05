import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';

/// Which part of my wallet (WalletDtos.EWalletView): USABLE unused and valid, USED taken by an order, EXPIRED past
/// validity or withdrawn.
enum WalletView {
  usable('USABLE'),
  used('USED'),
  expired('EXPIRED');

  final String apiValue;
  const WalletView(this.apiValue);

  String get labelKey => 'coupon_tab_$name';
}

/// A coupon's conditions (WalletDtos.CouponSnapshot / the claimable list).
class CouponSnapshotModel {
  final String? id;
  final String? name;

  /// PERCENT | AMOUNT
  final String? type;
  final Object? value;
  final Object? maxDiscount;
  final Object? minSubtotal;

  /// FAMILY, SILVER, GOLD, VIP
  final String? minGrade;

  const CouponSnapshotModel({
    this.id,
    this.name,
    this.type,
    this.value,
    this.maxDiscount,
    this.minSubtotal,
    this.minGrade,
  });

  bool get isPercent => type == 'PERCENT';

  factory CouponSnapshotModel.fromJson(Map<String, dynamic> json) =>
      CouponSnapshotModel(
        id: JsonHelper.toStr(json['id']),
        name: JsonHelper.toStr(json['name']),
        type: JsonHelper.toStr(json['type']),
        value: json['value'],
        maxDiscount: json['maxDiscount'],
        minSubtotal: json['minSubtotal'],
        minGrade: JsonHelper.toStr(json['minGrade']),
      );
}

/// One entry of my wallet (WalletDtos.WalletEntryDto).
class WalletEntryModel {
  final String? id;

  /// AVAILABLE, RESERVED, APPLIED, USED, VOIDED, WITHDRAWN
  final String? status;
  final String? validFrom;

  /// Exclusive end (UTC).
  final String? validUntil;

  /// Seoul days left after today, 0 = last day; null when not usable.
  final int? daysLeft;
  final String? issuedAt;
  final CouponSnapshotModel coupon;

  const WalletEntryModel({
    this.id,
    this.status,
    this.validFrom,
    this.validUntil,
    this.daysLeft,
    this.issuedAt,
    this.coupon = const CouponSnapshotModel(),
  });

  factory WalletEntryModel.fromJson(Map<String, dynamic> json) {
    final coupon = JsonHelper.toMap(json['coupon']);
    return WalletEntryModel(
      id: JsonHelper.toStr(json['id']),
      status: JsonHelper.toStr(json['status']),
      validFrom: JsonHelper.toStr(json['validFrom']),
      validUntil: JsonHelper.toStr(json['validUntil']),
      daysLeft: JsonHelper.toInt(json['daysLeft']),
      issuedAt: JsonHelper.toStr(json['issuedAt']),
      coupon: coupon == null
          ? const CouponSnapshotModel()
          : CouponSnapshotModel.fromJson(coupon),
    );
  }

  static IPage<WalletEntryModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, WalletEntryModel.fromJson)
      : const IPage();
}

/// A DOWNLOAD coupon issuing now (WalletDtos.ClaimableCouponDto); [claimed] = I already hold one.
class ClaimableCouponModel {
  final CouponSnapshotModel coupon;
  final String? issueEndsAt;

  /// PERIOD | DAYS
  final String? validityType;
  final int? validityDays;
  final String? endsAt;
  final bool claimed;

  const ClaimableCouponModel({
    this.coupon = const CouponSnapshotModel(),
    this.issueEndsAt,
    this.validityType,
    this.validityDays,
    this.endsAt,
    this.claimed = false,
  });

  String? get id => coupon.id;

  ClaimableCouponModel copyWith({bool? claimed}) => ClaimableCouponModel(
    coupon: coupon,
    issueEndsAt: issueEndsAt,
    validityType: validityType,
    validityDays: validityDays,
    endsAt: endsAt,
    claimed: claimed ?? this.claimed,
  );

  factory ClaimableCouponModel.fromJson(Map<String, dynamic> json) =>
      ClaimableCouponModel(
        coupon: CouponSnapshotModel.fromJson(json),
        issueEndsAt: JsonHelper.toStr(json['issueEndsAt']),
        validityType: JsonHelper.toStr(json['validityType']),
        validityDays: JsonHelper.toInt(json['validityDays']),
        endsAt: JsonHelper.toStr(json['endsAt']),
        claimed: json['claimed'] == true,
      );

  static IPage<ClaimableCouponModel> pageFromJson(Object? raw) =>
      raw is Map<String, dynamic>
      ? IPage.fromJson(raw, ClaimableCouponModel.fromJson)
      : const IPage();
}
