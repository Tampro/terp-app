import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(int status, Object body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  group('envelope', () {
    test('unwraps data and parses it, sends locale headers', () async {
      late http.Request seen;
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(),
        refresher: (_) async => null,
        languageCode: 'en',
        timezone: 'Asia/Seoul',
        client: MockClient((req) async {
          seen = req;
          return _json(200, {
            'result': true,
            'code': 'OK',
            'data': {'name': '홈'},
          });
        }),
      );

      final r = await client.getData<String>(
        '/v1/x',
        query: {'storeId': null, 'q': 'a'},
        parse: (d) => (d as Map)['name'] as String,
      );

      expect(r.isSuccess, isTrue);
      expect(r.statusCode, 200);
      expect(r.code, 'OK');
      expect(r.data, '홈');
      expect(seen.url.toString(), 'http://api/v1/x?q=a');
      expect(seen.headers['Accept-Language'], 'en');
      expect(seen.headers['X-Client-Timezone'], 'Asia/Seoul');
      expect(seen.headers.containsKey('Authorization'), isFalse);
    });

    test('failure keeps code, message and field errors', () async {
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(),
        refresher: (_) async => null,
        client: MockClient(
          (_) async => _json(400, {
            'result': false,
            'code': 'MEM_005',
            'message': '약관 동의 필요',
            'errors': [
              {'field': 'termsAgreed', 'message': 'must be true'},
            ],
          }),
        ),
      );

      final r = await client.postData<Object>('/v1/me', {'a': 1});

      expect(r.isSuccess, isFalse);
      expect(r.statusCode, 400);
      expect(r.code, 'MEM_005');
      expect(r.message, '약관 동의 필요');
      expect(r.errors.single.field, 'termsAgreed');
    });

    test('result=false on 200 is a failure', () async {
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(),
        refresher: (_) async => null,
        client: MockClient(
          (_) async => _json(200, {'result': false, 'code': 'X'}),
        ),
      );
      expect((await client.getData('/v1/x')).isSuccess, isFalse);
    });

    test('network error gives status 0', () async {
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(),
        refresher: (_) async => null,
        client: MockClient((_) async => throw http.ClientException('down')),
      );
      final r = await client.getData('/v1/x');
      expect(r.statusCode, 0);
      expect(r.isNetworkError, isTrue);
    });
  });

  group('401 refresh', () {
    test(
      'concurrent 401s share one refresh, then each request retries once',
      () async {
        final storage = MemoryTokenStorage(
          const Tokens(accessToken: 'old', refreshToken: 'r1'),
        );
        var refreshCalls = 0;
        final gate = Completer<void>();
        final client = ApiClient(
          baseUrl: 'http://api',
          tokenStorage: storage,
          refresher: (refreshToken) async {
            refreshCalls++;
            expect(refreshToken, 'r1');
            await gate.future;
            return const Tokens(accessToken: 'new', refreshToken: 'r2');
          },
          client: MockClient((req) async {
            final auth = req.headers['Authorization'];
            if (auth == 'Bearer new') return _json(200, {'data': req.url.path});
            return _json(401, {'result': false, 'code': 'UNAUTHORIZED'});
          }),
        );

        final a = client.getData<String>('/v1/a');
        final b = client.getData<String>('/v1/b');
        await Future<void>.delayed(Duration.zero);
        gate.complete();
        final results = await Future.wait([a, b]);

        expect(refreshCalls, 1);
        expect(results.map((r) => r.data), ['/v1/a', '/v1/b']);
        expect((await storage.read())?.refreshToken, 'r2');
      },
    );

    test(
      'refresh failure clears tokens and reports the session expired',
      () async {
        final storage = MemoryTokenStorage(
          const Tokens(accessToken: 'old', refreshToken: 'r1'),
        );
        var expired = 0;
        var calls = 0;
        final client = ApiClient(
          baseUrl: 'http://api',
          tokenStorage: storage,
          refresher: (_) async => null,
          client: MockClient((_) async {
            calls++;
            return _json(401, {'result': false});
          }),
        )..onSessionExpired = () => expired++;

        final r = await client.getData('/v1/me');

        expect(r.statusCode, 401);
        expect(calls, 1, reason: 'no retry after a failed refresh');
        expect(expired, 1);
        expect(await storage.read(), isNull);
      },
    );

    test('a second 401 after the retry does not refresh again', () async {
      var refreshCalls = 0;
      var calls = 0;
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(
          const Tokens(accessToken: 'old', refreshToken: 'r1'),
        ),
        refresher: (_) async {
          refreshCalls++;
          return const Tokens(accessToken: 'new', refreshToken: 'r2');
        },
        client: MockClient((_) async {
          calls++;
          return _json(401, {'result': false});
        }),
      );

      final r = await client.getData('/v1/me');

      expect(r.statusCode, 401);
      expect(refreshCalls, 1);
      expect(calls, 2);
    });

    test('public calls (auth: false) never refresh', () async {
      var refreshCalls = 0;
      final client = ApiClient(
        baseUrl: 'http://api',
        tokenStorage: MemoryTokenStorage(
          const Tokens(accessToken: 'old', refreshToken: 'r1'),
        ),
        refresher: (_) async {
          refreshCalls++;
          return null;
        },
        client: MockClient((req) async {
          expect(req.headers.containsKey('Authorization'), isFalse);
          return _json(401, {});
        }),
      );
      await client.getData('/v1/public', auth: false);
      expect(refreshCalls, 0);
    });
  });

  group('multipart', () {
    test(
      'sends the file part with auth and retries once after refresh',
      () async {
        final storage = MemoryTokenStorage();
        await storage.write(
          const Tokens(accessToken: 'old', refreshToken: 'r'),
        );
        final seen = <http.Request>[];
        final client = ApiClient(
          baseUrl: 'http://api',
          tokenStorage: storage,
          refresher: (_) async =>
              const Tokens(accessToken: 'new', refreshToken: 'r2'),
          client: MockClient((req) async {
            seen.add(req);
            return seen.length == 1
                ? _json(401, {'result': false})
                : _json(200, {
                    'result': true,
                    'data': {'id': '3'},
                  });
          }),
        );

        final r = await client.postMultipart<String>(
          '/v1/q/3/photos',
          field: 'file',
          bytes: [1, 2, 3],
          fileName: 'a.png',
          contentType: 'image/png',
          parse: (d) => (d as Map)['id'] as String,
        );

        expect(r.data, '3');
        expect(seen, hasLength(2));
        expect(seen[0].headers['Authorization'], 'Bearer old');
        expect(seen[1].headers['Authorization'], 'Bearer new');
        expect(seen[1].method, 'POST');
        expect(
          seen[1].headers['content-type'],
          startsWith('multipart/form-data'),
        );
        final body = utf8.decode(seen[1].bodyBytes, allowMalformed: true);
        expect(body, contains('name="file"; filename="a.png"'));
        expect(body, contains('content-type: image/png'));
      },
    );
  });
}
