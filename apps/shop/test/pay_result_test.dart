import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/features/order/domain/models/pay_result.dart';
import 'package:homeplus_express/features/order/screens/payment_web_screen.dart';

void main() {
  group('PayResult.tryParse', () {
    test('reads the backend deep link', () {
      final r = PayResult.tryParse(
        'homeplus-express://pay-result?moid=PX1&orderNo=HE1&status=APPROVED',
      );
      expect(r?.outcome, PayOutcome.approved);
      expect(r?.orderNo, 'HE1');
    });

    test('maps every status, unknown otherwise', () {
      String l(String s) => 'homeplus-express://pay-result?status=$s';
      expect(PayResult.tryParse(l('FAILED'))?.outcome, PayOutcome.failed);
      expect(PayResult.tryParse(l('PENDING'))?.outcome, PayOutcome.pending);
      expect(PayResult.tryParse(l('STOPPED'))?.outcome, PayOutcome.stopped);
      expect(PayResult.tryParse(l('EXPIRED'))?.outcome, PayOutcome.expired);
      expect(PayResult.tryParse(l('??'))?.outcome, PayOutcome.unknown);
    });

    test('ignores other links', () {
      expect(PayResult.tryParse('https://example.com/pay-result'), isNull);
      expect(PayResult.tryParse('homeplus-express://callback?code=x'), isNull);
    });
  });

  group('payIntentTarget', () {
    test('turns an Android intent link into the app scheme + package', () {
      final t = payIntentTarget(
        'intent://pay?x=1#Intent;scheme=ispmobile;package=kvp.jjy.MispAndroid320;end',
      );
      expect(t.url, 'ispmobile://pay?x=1');
      expect(t.package, 'kvp.jjy.MispAndroid320');
    });

    test('leaves a plain app scheme alone', () {
      final t = payIntentTarget('kakaotalk://kakaopay/x');
      expect(t.url, 'kakaotalk://kakaopay/x');
      expect(t.package, isNull);
    });
  });
}
