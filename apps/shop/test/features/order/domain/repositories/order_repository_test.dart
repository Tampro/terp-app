import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/repositories/order_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'place posts PlaceForm with walletCouponId and without couponCode',
    () async {
      late http.Request seen;
      final repo = OrderRepository(
        apiClient: ApiClient(
          baseUrl: 'http://api',
          tokenStorage: MemoryTokenStorage(),
          refresher: (_) async => null,
          client: MockClient((req) async {
            seen = req;
            return http.Response(
              jsonEncode({
                'result': true,
                'data': {
                  'orderNo': 'HE-20261205-000042',
                  'status': 'PENDING_PAYMENT',
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        ),
      );

      final result = await repo.place(
        '7',
        const PlaceOrderBody(
          addressId: '12',
          substitution: Substitution.allow,
          usePoints: 500,
          walletCouponId: '31',
        ),
      );

      expect(result.data?.orderNo, 'HE-20261205-000042');
      expect(seen.method, 'POST');
      expect(seen.url.path, endsWith('/stores/7/orders'));
      final body = jsonDecode(seen.body) as Map<String, dynamic>;
      expect(body['walletCouponId'], 31);
      expect(body['usePoints'], 500);
      expect(body.containsKey('couponCode'), isFalse);
      expect(seen.body.contains('couponCode'), isFalse);
    },
  );
}
