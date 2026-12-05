import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';

/// Shaped like order-service CartService.CartDto (BigDecimal as numbers or strings, Instant as ISO text).
const Map<String, dynamic> cartFixture = {
  'storeId': '7',
  'lines': [
    {
      'itemId': '101',
      'name': '새우깡',
      'salePrice': 1500,
      'quantity': 3,
      'lineTotal': '4500.00',
      'purchaseLimitQty': 5,
      'soldOut': false,
      'available': true,
      'keep': false,
      'addedAt': '2026-12-01T00:00:00Z',
      'promoId': '9',
      'promoName': '과자 2+1',
      'buyQty': 2,
      'promoDiscount': 1500,
    },
    {
      'itemId': '102',
      'name': '소주',
      'salePrice': 1900,
      'quantity': 1,
      'lineTotal': 0,
      'purchaseLimitQty': null,
      'soldOut': true,
      'available': false,
      'keep': false,
      'addedAt': '2026-12-01T00:00:00Z',
      'promoId': null,
      'promoName': null,
      'buyQty': null,
      'promoDiscount': 0,
    },
  ],
  'subtotal': 4500,
  'deliveryFee': 3000,
  'bagFee': 100,
  'bagRequested': true,
  'total': 2100,
  'minOrderAmount': 10000,
  'minimumReached': false,
  'freeDeliveryThreshold': 30000,
  'orderableNow': true,
  'opensAt': null,
  'couponCode': 'WELCOME',
  'discount': 1000,
  'couponError': null,
  'pointsUsed': 0,
  'pointsError': 'MIL_004',
  'promoDiscount': 1500,
  'walletCouponId': '31',
  'coupons': [
    {
      'walletCouponId': '31',
      'couponId': '4',
      'name': '웰컴 쿠폰',
      'type': 'AMOUNT',
      'value': 1000,
      'maxDiscount': null,
      'minSubtotal': 0,
      'validUntil': '2026-12-31T15:00:00Z',
      'daysLeft': 26,
      'discount': 1000,
      'error': null,
    },
    {
      'walletCouponId': '32',
      'couponId': '5',
      'name': 'VIP 10%',
      'type': 'PERCENT',
      'value': 10,
      'maxDiscount': 5000,
      'minSubtotal': 20000,
      'validUntil': '2026-12-31T15:00:00Z',
      'daysLeft': 26,
      'discount': 0,
      'error': 'CPN_009',
    },
  ],
};

void main() {
  test('CartDto → lines, totals, previews and usable coupons', () {
    final cart = CartModel.fromJson(cartFixture);

    expect(cart.storeId, '7');
    expect(cart.lines, hasLength(2));
    final first = cart.lines.first;
    expect(first.itemId, '101');
    expect(first.quantity, 3);
    expect(first.purchaseLimitQty, 5);
    expect(first.buyQty, 2);
    expect(first.promoName, '과자 2+1');
    expect(first.isBuyable, isTrue);
    expect(cart.lines[1].isBuyable, isFalse);
    expect(cart.lines[1].purchaseLimitQty, isNull);

    expect(cart.bagRequested, isTrue);
    expect(cart.minimumReached, isFalse);
    expect(cart.hasBuyable, isTrue);
    expect(cart.canCheckout, isFalse, reason: 'minimum not reached');
    expect(cart.pointsError, 'MIL_004');
    expect(cart.couponError, isNull);
    expect(cart.walletCouponId, '31');
    expect(cart.itemCount, 4);

    expect(cart.coupons, hasLength(2));
    expect(cart.coupons.first.applies, isTrue);
    expect(cart.coupons.first.daysLeft, 26);
    expect(cart.coupons[1].applies, isFalse);
    expect(cart.coupons[1].error, 'CPN_009');
  });

  test('missing fields fall back safely', () {
    final cart = CartModel.fromJson(const {});
    expect(cart.lines, isEmpty);
    expect(cart.coupons, isEmpty);
    expect(cart.orderableNow, isTrue);
    expect(cart.canCheckout, isFalse);
  });

  test('plus-one RunningDto list', () {
    final list = PlusOneModel.listFromJson([
      {
        'id': '9',
        'name': '과자 2+1',
        'buyQty': 2,
        'endsAt': '2026-12-31T15:00:00Z',
        'itemIds': ['101', 102],
      },
    ]);
    expect(list.single.buyQty, 2);
    expect(list.single.itemIds, ['101', '102']);
  });

  test('paused / maintenance (P10) block checkout', () {
    final paused = CartModel.fromJson({
      ...cartFixture,
      'orderableNow': false,
      'minimumReached': true,
      'paused': true,
      'pauseMessage': '폭설로 잠시 쉽니다',
      'resumeAt': '2026-12-05T05:00:00Z',
      'maintenance': false,
      'maintenanceMessage': null,
    });
    expect(paused.paused, isTrue);
    expect(paused.pauseMessage, '폭설로 잠시 쉽니다');
    expect(paused.resumeAt, '2026-12-05T05:00:00Z');
    expect(paused.ordersBlocked, isTrue);
    expect(paused.canCheckout, isFalse);

    // orderableNow true alone would allow it: the flags still block.
    const maintenance = CartModel(
      lines: [CartLineModel(itemId: '1')],
      maintenance: true,
      maintenanceMessage: '점검',
    );
    expect(maintenance.ordersBlocked, isTrue);
    expect(maintenance.canCheckout, isFalse);

    const open = CartModel(lines: [CartLineModel(itemId: '1')]);
    expect(open.ordersBlocked, isFalse);
    expect(open.canCheckout, isTrue);
    // A backend before P10 sends neither flag.
    expect(CartModel.fromJson(const {'lines': []}).ordersBlocked, isFalse);
  });
}
