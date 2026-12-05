import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';

/// Keys built at run time (statuses, wallet tabs, backend codes) are not seen by the `'key'.tr` scan.
void main() {
  test('status, tab and code keys exist in ko.json', () {
    final ko = jsonDecode(
      File('assets/language/ko.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final keys = [
      for (final s in OrderStatus.orderStatuses) OrderStatus.orderKey(s)!,
      for (final s in OrderStatus.deliveryStatuses) OrderStatus.deliveryKey(s)!,
      for (final v in WalletView.values) v.labelKey,
      for (final g in Grade.values) Grade.labelKey(g)!,
      'grade_next_both',
      'grade_next_spend',
      'grade_next_orders',
      for (final t in MileageType.values) MileageType.labelKey(t)!,
      for (final k in AftersaleKind.values) k.titleKey,
      for (final k in AftersaleKind.values) k.labelKey,
      for (final k in AftersaleKind.values)
        for (final s in AftersaleStatus.forKind(k))
          AftersaleStatus.labelKey(s)!,
      'as_cancel_not_allowed',
      for (final r in AftersaleReason.values) r.labelKey,
      for (final s in AftersaleStatus.values) AftersaleStatus.labelKey(s)!,
      for (final s in ReviewSort.values) s.labelKey,
      for (final k in InquiryKind.values) k.labelKey,
      for (final c in InquiryCategory.values) c.labelKey,
      InquiryStatus.labelKey(InquiryStatus.open)!,
      InquiryStatus.labelKey(InquiryStatus.answered)!,
      for (final r in PauseReason.values) PauseReason.labelKey(r)!,
      for (final k in NoticeKind.values) NoticeKind.labelKey(k),
      for (final c in const [
        'CPN_007',
        'CPN_008',
        'CPN_009',
        'CPN_010',
        'CPN_011',
        'CPN_012',
        'CPN_017',
        'CPN_019',
        'MIL_003',
        'MIL_004',
        'MIL_005',
        'MIL_006',
      ])
        'code_${c.toLowerCase()}',
    ];
    for (final k in keys) {
      expect(ko.containsKey(k), isTrue, reason: k);
    }
  });
}
