import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/repositories/aftersale_repository_interface.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';

/// ReturnDtos.ReturnDto.
const _return = {
  'id': '5',
  'returnNo': 'RT-20261203-000001',
  'orderId': '9',
  'orderNo': 'HE-20261201-000001',
  'storeId': '7',
  'storeName': '서초점',
  'customerId': '42',
  'status': 'APPROVED',
  'reason': 'CHANGE_OF_MIND',
  'note': '마음이 바뀜',
  'rejectNote': null,
  'goodsAmount': 12000,
  'refundShare': '11000.00',
  'pickupFee': 3000,
  'refundAmount': '8000.00',
  'pointsBack': 100,
  'earnedBack': 10,
  'createdDate': '2026-12-03T01:00:00Z',
  'approvedAt': '2026-12-03T02:00:00Z',
  'rejectedAt': null,
  'completedAt': null,
  'lines': [
    {
      'itemId': '11',
      'name': '계란 10구',
      'quantity': 2,
      'unitPrice': 6000,
      'share': '11000.00',
    },
  ],
};

/// ExchangeDtos.ExchangeDto.
const _exchange = {
  'id': '6',
  'exchangeNo': 'EX-20261204-000001',
  'orderNo': 'HE-20261201-000001',
  'status': 'DISPATCHED',
  'reason': 'DEFECT',
  'lines': [
    {'itemId': '12', 'name': '우유', 'quantity': 1},
  ],
  'createdDate': '2026-12-04T01:00:00Z',
  'convertedReturnId': null,
};

class _Repo implements AftersaleRepositoryInterface {
  ApiResult<List<AftersaleRequestModel>>? exchangeResult;
  AftersaleRequestBody? sent;

  @override
  Future<ApiResult<List<AftersaleRequestModel>>> getRequests(
    AftersaleKind kind,
    String orderNo,
  ) async {
    if (kind == AftersaleKind.exchange && exchangeResult != null) {
      return exchangeResult!;
    }
    return ApiResult(
      statusCode: 200,
      data: AftersaleRequestModel.listFromJson(kind, [
        kind == AftersaleKind.ret ? _return : _exchange,
      ]),
    );
  }

  @override
  Future<ApiResult<AftersaleRequestModel>> request(
    AftersaleKind kind,
    String orderNo,
    AftersaleRequestBody body,
  ) async {
    sent = body;
    return ApiResult(statusCode: 200, data: AftersaleRequestModel(kind: kind));
  }

  (AftersaleKind, String?, int, int)? mineArgs;
  (AftersaleKind, String)? cancelled;

  @override
  Future<ApiResult<IPage<AftersaleRequestModel>>> getMine(
    AftersaleKind kind,
    String? status,
    int page,
    int size,
  ) async {
    mineArgs = (kind, status, page, size);
    return ApiResult(
      statusCode: 200,
      data: AftersaleRequestModel.pageFromJson(kind, {
        'content': [kind == AftersaleKind.ret ? _return : _exchange],
        'page': page,
        'size': size,
        'totalElements': 1,
        'totalPages': 1,
        'last': true,
      }),
    );
  }

  @override
  Future<ApiResult<AftersaleRequestModel>> getOne(
    AftersaleKind kind,
    String number,
  ) async => ApiResult(
    statusCode: 200,
    data: AftersaleRequestModel.fromJson(
      kind,
      kind == AftersaleKind.ret ? _return : _exchange,
    ),
  );

  @override
  Future<ApiResult<AftersaleRequestModel>> cancel(
    AftersaleKind kind,
    String number,
  ) async {
    cancelled = (kind, number);
    return ApiResult(
      statusCode: 200,
      data: AftersaleRequestModel.fromJson(kind, {
        ...(kind == AftersaleKind.ret ? _return : _exchange),
        'status': 'CANCELLED',
      }),
    );
  }
}

void main() {
  test('ReturnDto and ExchangeDto parse', () {
    final r = AftersaleRequestModel.fromJson(AftersaleKind.ret, _return);
    expect(r.number, 'RT-20261203-000001');
    expect(r.status, 'APPROVED');
    expect(r.refundAmount, '8000.00');
    expect(r.pointsBack, 100);
    expect(r.lines.single.quantity, 2);
    final e = AftersaleRequestModel.fromJson(AftersaleKind.exchange, _exchange);
    expect(e.number, 'EX-20261204-000001');
    expect(e.lines.single.name, '우유');
    expect(
      AftersaleStatus.labelKey('DELIVERY_FAILED'),
      'as_st_delivery_failed',
    );
    expect(AftersaleStatus.reasonKey('WRONG_ITEM'), 'as_reason_wrong_item');
  });

  test('request body: numeric item ids, blank note dropped', () {
    const body = AftersaleRequestBody(
      reason: AftersaleReason.defect,
      note: '  ',
      lines: {'11': 2, 'abc': 1},
    );
    expect(body.toJson(), {
      'reason': 'DEFECT',
      'note': null,
      'lines': [
        {'itemId': 11, 'quantity': 2},
        {'itemId': 'abc', 'quantity': 1},
      ],
    });
  });

  test('picked lines are capped by ordered minus cancelled', () {
    const lines = [
      OrderLineModel(itemId: '1', quantity: 3, cancelledQuantity: 1),
      OrderLineModel(itemId: '2', quantity: 1),
      OrderLineModel(itemId: '3', quantity: 2, cancelledQuantity: 2),
      OrderLineModel(quantity: 5),
    ];
    expect(AftersaleService.pickedLines(lines, {'1': 5, '2': 0, '3': 1}), {
      '1': 2,
    });
    expect(AftersaleService.returnable(lines[2]), 0);
  });

  test('exchange refuses change of mind; nothing picked is refused', () {
    expect(
      AftersaleReason.allowedFor(AftersaleKind.exchange),
      isNot(contains(AftersaleReason.changeOfMind)),
    );
    expect(
      AftersaleService.problem(
        AftersaleKind.exchange,
        const AftersaleRequestBody(
          reason: AftersaleReason.changeOfMind,
          lines: {'1': 1},
        ),
      ),
      'as_exchange_note',
    );
    expect(
      AftersaleService.problem(
        AftersaleKind.ret,
        const AftersaleRequestBody(
          reason: AftersaleReason.changeOfMind,
          lines: {},
        ),
      ),
      'as_pick_one',
    );
  });

  test(
    'requests of both kinds, newest first; a failure fails the list',
    () async {
      final repo = _Repo();
      final service = AftersaleService(aftersaleRepository: repo);
      final ok = await service.getRequests('HE-1');
      expect(ok.data!.map((r) => r.kind), [
        AftersaleKind.exchange,
        AftersaleKind.ret,
      ]);
      repo.exchangeResult = const ApiResult(
        statusCode: 404,
        result: false,
        code: 'ORD_018',
        message: 'not yours',
      );
      final failed = await service.getRequests('HE-1');
      expect(failed.isSuccess, isFalse);
      expect(failed.code, 'ORD_018');
    },
  );

  test('an invalid request is not sent', () async {
    final repo = _Repo();
    final service = AftersaleService(aftersaleRepository: repo);
    final r = await service.request(
      AftersaleKind.ret,
      'HE-1',
      const AftersaleRequestBody(reason: AftersaleReason.defect, lines: {}),
    );
    expect(r.code, AftersaleService.localProblemCode);
    expect(repo.sent, isNull);
    await service.request(
      AftersaleKind.ret,
      'HE-1',
      const AftersaleRequestBody(
        reason: AftersaleReason.defect,
        lines: {'1': 1},
      ),
    );
    expect(repo.sent, isNotNull);
  });

  test('ReturnDto parses the order, refund breakdown and dates', () {
    final r = AftersaleRequestModel.fromJson(AftersaleKind.ret, _return);
    expect(r.number, 'RT-20261203-000001');
    expect(r.orderNo, 'HE-20261201-000001');
    expect(r.storeName, '서초점');
    expect(r.refundShare, '11000.00');
    expect(r.earnedBack, 10);
    expect(r.approvedAt, '2026-12-03T02:00:00Z');
    expect(r.rejectedAt, isNull);
    expect(r.isCancellable, isFalse);
    expect(
      AftersaleRequestModel.fromJson(AftersaleKind.exchange, {
        ..._exchange,
        'status': 'REQUESTED',
      }).isCancellable,
      isTrue,
    );
  });

  test('CANCELLED is a known status of both kinds', () {
    expect(AftersaleStatus.labelKey('CANCELLED'), 'as_st_cancelled');
    for (final k in AftersaleKind.values) {
      expect(AftersaleStatus.forKind(k), contains('CANCELLED'));
      for (final s in AftersaleStatus.forKind(k)) {
        expect(AftersaleStatus.values, contains(s));
      }
    }
    expect(
      AftersaleStatus.forKind(AftersaleKind.ret),
      isNot(contains('DISPATCHED')),
    );
  });

  test(
    'my list pages with size 20 and drops a status the kind has not',
    () async {
      final repo = _Repo();
      final service = AftersaleService(aftersaleRepository: repo);
      final page = await service.getMine(
        AftersaleKind.ret,
        1,
        status: 'REQUESTED',
      );
      expect(repo.mineArgs, (AftersaleKind.ret, 'REQUESTED', 1, 20));
      expect(page.data!.content.single.number, 'RT-20261203-000001');
      await service.getMine(AftersaleKind.ret, 0, status: 'DISPATCHED');
      expect(repo.mineArgs, (AftersaleKind.ret, null, 0, 20));
      await service.getMine(AftersaleKind.exchange, 0, status: 'DISPATCHED');
      expect(repo.mineArgs, (AftersaleKind.exchange, 'DISPATCHED', 0, 20));
    },
  );

  test('cancel only sends a REQUESTED request', () async {
    final repo = _Repo();
    final service = AftersaleService(aftersaleRepository: repo);
    final approved = AftersaleRequestModel.fromJson(AftersaleKind.ret, _return);
    final refused = await service.cancel(approved);
    expect(refused.code, AftersaleService.localProblemCode);
    expect(repo.cancelled, isNull);

    final requested = AftersaleRequestModel.fromJson(AftersaleKind.exchange, {
      ..._exchange,
      'status': 'REQUESTED',
    });
    final ok = await service.cancel(requested);
    expect(repo.cancelled, (AftersaleKind.exchange, 'EX-20261204-000001'));
    expect(ok.data!.status, AftersaleStatus.cancelled);
  });
}
