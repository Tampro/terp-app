import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';

/// Shaped like order-service OrderDtos.OrderDto as the customer gets it (Back Office fields null).
const Map<String, dynamic> orderFixture = {
  'id': '55',
  'orderNo': 'HE-20261205-000042',
  'status': 'PENDING_PAYMENT',
  'failureReason': null,
  'storeId': '7',
  'storeName': '가산점',
  'customerId': '3',
  'substitution': 'ALLOW',
  'lines': [
    {
      'itemId': '101',
      'name': '새우깡',
      'sku': 'SKU-1',
      'unitPrice': 1500,
      'quantity': 3,
      'lineTotal': '4500.00',
      'cancelledQuantity': 1,
      'promoDiscount': 1500,
    },
  ],
  'subtotal': 4500,
  'deliveryFee': 3000,
  'bagFee': 100,
  'total': 5100,
  'recipientName': '홍길동',
  'phone': '010-1234-5678',
  'postcode': '08502',
  'address1': '서울 금천구 가산로 106',
  'address2': '101-1203',
  'lat': 37.4752,
  'lon': 126.894,
  'deliveryNote': null,
  'note': '문 앞에 놓아 주세요',
  'createdDate': '2026-12-05T01:00:00Z',
  'paidAt': null,
  'cancelledAt': null,
  'journalStatus': null,
  'journalEntryNo': null,
  'journalError': null,
  'deliveryStatus': null,
  'deliveryStatusAt': null,
  'email': 'a@example.com',
  'couponCode': null,
  'discount': 1000,
  'pointsUsed': 500,
  'refundedAt': null,
  'cancelReason': null,
  'adjustedAmount': null,
  'promoDiscount': 1500,
  'customerCouponId': '31',
};

void main() {
  test('OrderDto → order', () {
    final o = OrderModel.fromJson(orderFixture);
    expect(o.orderNo, 'HE-20261205-000042');
    expect(o.status, OrderStatus.pendingPayment);
    expect(o.lines.single.cancelledQuantity, 1);
    expect(o.lines.single.quantity, 3);
    expect(o.pointsUsed, 500);
    expect(o.customerCouponId, '31');
    expect(o.storeName, '가산점');
  });

  test('order page', () {
    final page = OrderModel.pageFromJson({
      'content': [orderFixture],
      'page': 0,
      'size': 20,
      'totalElements': 1,
      'totalPages': 1,
      'last': true,
    });
    expect(page.content.single.orderNo, 'HE-20261205-000042');
    expect(page.last, isTrue);
  });

  group('place-order body', () {
    test('sends walletCouponId and never couponCode', () {
      final json = const PlaceOrderBody(
        addressId: '12',
        substitution: Substitution.deny,
        note: '  벨 두 번  ',
        usePoints: 1000,
        walletCouponId: '31',
      ).toJson();
      expect(json.containsKey('couponCode'), isFalse);
      expect(json['walletCouponId'], 31);
      expect(json['addressId'], 12);
      expect(json['substitution'], 'DENY');
      expect(json['note'], '벨 두 번');
      expect(json['usePoints'], 1000);
      expect(json.keys.toSet(), {
        'addressId',
        'substitution',
        'note',
        'usePoints',
        'walletCouponId',
      });
    });

    test('without coupon / points / note they are null', () {
      final json = const PlaceOrderBody(
        addressId: '12',
        substitution: Substitution.allow,
        note: ' ',
        usePoints: 0,
      ).toJson();
      expect(json.containsKey('couponCode'), isFalse);
      expect(json['walletCouponId'], isNull);
      expect(json['usePoints'], isNull);
      expect(json['note'], isNull);
      expect(json['substitution'], 'ALLOW');
    });
  });

  test('status labels and rules', () {
    expect(OrderStatus.orderKey('PAYMENT_FAILED'), 'ord_status_payment_failed');
    expect(OrderStatus.orderKey('WHATEVER'), isNull);
    expect(OrderStatus.deliveryKey('PICKED_UP'), 'delivery_status_picked_up');
    expect(OrderStatus.canCancel('PENDING_PAYMENT'), isTrue);
    expect(OrderStatus.canCancel('PAYMENT_FAILED'), isTrue);
    // AP-05: paid orders can be cancelled (refunded) only while delivery is READY or not created yet.
    expect(OrderStatus.canCancel('PAID'), isTrue);
    expect(OrderStatus.canCancel('PAID', deliveryStatus: 'READY'), isTrue);
    expect(OrderStatus.isRefundCancel('PAID', deliveryStatus: 'READY'), isTrue);
    expect(OrderStatus.isRefundCancel('PENDING_PAYMENT'), isFalse);
    for (final d in ['ASSIGNED', 'PICKED_UP', 'DELIVERED']) {
      expect(OrderStatus.canCancel('PAID', deliveryStatus: d), isFalse);
    }
    for (final s in ['CANCELLED', 'EXPIRED', 'REFUNDED']) {
      expect(OrderStatus.canCancel(s), isFalse);
    }
    expect(OrderStatus.canPay('PENDING_PAYMENT'), isTrue);
    expect(OrderStatus.canPay('PAYMENT_FAILED'), isFalse);
  });

  test('mileage account', () {
    final m = MileageModel.fromJson({
      'customerId': '3',
      'balance': 12340,
      'expiringSoon': 200,
      'entries': [],
      'totalEntries': 0,
    });
    expect(m.balance, 12340);
    expect(m.expiringSoon, 200);
  });
}
