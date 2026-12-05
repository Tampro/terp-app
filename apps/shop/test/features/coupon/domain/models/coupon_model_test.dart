import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';

void main() {
  test('WalletEntryDto with its CouponSnapshot', () {
    final e = WalletEntryModel.fromJson({
      'id': '31',
      'status': 'AVAILABLE',
      'validFrom': '2026-12-01T00:00:00Z',
      'validUntil': '2026-12-31T15:00:00Z',
      'daysLeft': 0,
      'issuedAt': '2026-12-01T00:00:00Z',
      'coupon': {
        'id': '4',
        'name': 'VIP 10%',
        'type': 'PERCENT',
        'value': 10,
        'maxDiscount': '5000.00',
        'minSubtotal': 20000,
        'minGrade': 'VIP',
      },
    });
    expect(e.id, '31');
    expect(e.daysLeft, 0);
    expect(e.coupon.isPercent, isTrue);
    expect(e.coupon.minGrade, 'VIP');
  });

  test('ClaimableCouponDto (flat) with claimed', () {
    final page = ClaimableCouponModel.pageFromJson({
      'content': [
        {
          'id': '4',
          'name': '웰컴 쿠폰',
          'type': 'AMOUNT',
          'value': 3000,
          'maxDiscount': null,
          'minSubtotal': 10000,
          'minGrade': null,
          'issueEndsAt': '2026-12-31T15:00:00Z',
          'validityType': 'DAYS',
          'validityDays': 7,
          'endsAt': '2027-01-31T15:00:00Z',
          'claimed': true,
        },
      ],
      'page': 0,
      'size': 20,
      'totalElements': 1,
      'totalPages': 1,
      'last': true,
    });
    final c = page.content.single;
    expect(c.id, '4');
    expect(c.coupon.isPercent, isFalse);
    expect(c.validityDays, 7);
    expect(c.claimed, isTrue);
    expect(c.copyWith(claimed: false).claimed, isFalse);
  });

  test('wallet views map to the backend values', () {
    expect(WalletView.values.map((v) => v.apiValue), [
      'USABLE',
      'USED',
      'EXPIRED',
    ]);
  });
}
