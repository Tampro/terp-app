import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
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
