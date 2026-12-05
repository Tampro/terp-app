import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/order/domain/services/order_service.dart';

void main() {
  group('points normalization (steps of 10, within the balance)', () {
    test('floors to 10', () {
      expect(OrderService.normalizePoints('1234', 5000), 1230);
      expect(OrderService.normalizePoints('9', 5000), 0);
    });
    test('caps at the balance floored to 10', () {
      expect(OrderService.normalizePoints('9999', 1235), 1230);
      expect(OrderService.normalizePoints('100', 0), 0);
    });
    test('ignores non-digits and empty input', () {
      expect(OrderService.normalizePoints('1,000 P', 5000), 1000);
      expect(OrderService.normalizePoints('', 5000), 0);
      expect(OrderService.normalizePoints('-50', 5000), 50);
    });
  });

  test('ORD_014 gives the waiting order number', () {
    expect(
      OrderService.pendingOrderNo(
        const ApiResult(
          statusCode: 400,
          result: false,
          code: 'ORD_014',
          message: '이 매장의 결제 대기 주문(HE-20261205-000042)이 있습니다.',
        ),
      ),
      'HE-20261205-000042',
    );
    expect(
      OrderService.pendingOrderNo(
        const ApiResult(statusCode: 400, result: false, code: 'ORD_010'),
      ),
      isNull,
    );
  });

  test('cancel reason is trimmed, capped at 150 and blank means none', () {
    expect(OrderService.cancelReason(null), isNull);
    expect(OrderService.cancelReason('   '), isNull);
    expect(OrderService.cancelReason('  changed my mind '), 'changed my mind');
    expect(OrderService.cancelReason('x' * 200)!.length, 150);
  });
}
