import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/domain/repositories/loyalty_repository_interface.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service.dart';

/// GradeDtos.MyGradeDto as the backend sends it.
const _grade = {
  'month': '2026-12',
  'grade': 'SILVER',
  'thresholds': [
    {'grade': 'FAMILY', 'minSpend': 0, 'minOrders': 0},
    {'grade': 'SILVER', 'minSpend': 200000, 'minOrders': 2},
    {'grade': 'GOLD', 'minSpend': '500000', 'minOrders': 4},
    {'grade': 'VIP', 'minSpend': 1000000, 'minOrders': 8},
  ],
  'running': {'spend': '320000.00', 'orders': 3},
  'next': {'grade': 'GOLD', 'spendMissing': 180000, 'ordersMissing': 1},
};

/// MileageDtos.AccountDto.
Map<String, dynamic> _statement(int count, int total) => {
  'customerId': '42',
  'balance': 1500,
  'expiringSoon': 200,
  'entries': [
    for (var i = 0; i < count; i++)
      {
        'id': '$i',
        'type': i.isEven ? 'EARN' : 'USE',
        'points': i.isEven ? 100 : -50,
        'orderNo': 'HE-20261201-00000$i',
        'reason': null,
        'createdDate': '2026-12-01T01:00:00Z',
      },
  ],
  'totalEntries': total,
};

class _Repo implements LoyaltyRepositoryInterface {
  final List<(int, int)> calls = [];

  @override
  Future<ApiResult<MyGradeModel>> getMyGrade() async =>
      ApiResult(statusCode: 200, data: MyGradeModel.fromJson(_grade));

  @override
  Future<ApiResult<MileageStatementModel>> getMileage(
    int page,
    int size,
  ) async {
    calls.add((page, size));
    return ApiResult(
      statusCode: 200,
      data: MileageStatementModel.fromJson(_statement(2, 22)),
    );
  }
}

void main() {
  test('MyGradeDto parses with running period and next grade', () {
    final g = MyGradeModel.fromJson(_grade);
    expect(g.grade, 'SILVER');
    expect(g.thresholds, hasLength(4));
    expect(g.thresholds[2].minOrders, 4);
    expect(g.runningSpend, '320000.00');
    expect(g.runningOrders, 3);
    expect(g.next?.grade, 'GOLD');
    expect(g.next?.ordersMissing, 1);
    expect(MyGradeModel.fromJson({'grade': 'VIP', 'next': null}).next, isNull);
    expect(Grade.labelKey('VIP'), 'grade_vip');
    expect(Grade.labelKey('BRONZE'), isNull);
  });

  test('next grade hint names only what is missing', () {
    expect(
      LoyaltyService.nextHint(
        const NextGradeModel(spendMissing: 1000, ordersMissing: 1),
      ),
      NextGradeHint.both,
    );
    expect(
      LoyaltyService.nextHintKey(const NextGradeModel(spendMissing: '5000.00')),
      'grade_next_spend',
    );
    expect(
      LoyaltyService.nextHintKey(
        const NextGradeModel(spendMissing: 0, ordersMissing: 2),
      ),
      'grade_next_orders',
    );
  });

  test('AccountDto parses and pages by totalEntries', () {
    final s = MileageStatementModel.fromJson(_statement(20, 45));
    expect(s.balance, 1500);
    expect(s.expiringSoon, 200);
    expect(s.entries.first.type, 'EARN');
    expect(s.entries[1].points, -50);
    final first = s.toPage(0, 20);
    expect(first.last, isFalse);
    expect(first.totalPages, 3);
    expect(
      MileageStatementModel.fromJson(_statement(5, 45)).toPage(2, 20).last,
      isTrue,
    );
    expect(
      const MileageStatementModel(totalEntries: 9).toPage(0, 20).last,
      isTrue,
    );
    expect(MileageType.labelKey('CLAWBACK'), 'mil_t_clawback');
  });

  test('service asks the statement with its page size', () async {
    final repo = _Repo();
    final service = LoyaltyService(loyaltyRepository: repo);
    await service.getStatement(1);
    expect(repo.calls.single, (1, 20));
    expect((await service.getMyGrade()).data?.grade, 'SILVER');
  });
}
