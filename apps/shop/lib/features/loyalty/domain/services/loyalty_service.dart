import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/domain/repositories/loyalty_repository_interface.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service_interface.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Which "what is missing" text to show for the next grade.
enum NextGradeHint { both, spend, orders }

class LoyaltyService implements LoyaltyServiceInterface {
  final LoyaltyRepositoryInterface loyaltyRepository;
  @override
  final int pageSize;
  LoyaltyService({
    required this.loyaltyRepository,
    this.pageSize = AppConstants.pageSize,
  });

  /// A grade needs BOTH the spend and the orders (backend GradeRules): name only what is still missing.
  static NextGradeHint nextHint(NextGradeModel next) {
    final spend = JsonHelper.toNum(next.spendMissing) ?? 0;
    if (spend > 0 && next.ordersMissing > 0) return NextGradeHint.both;
    return spend > 0 ? NextGradeHint.spend : NextGradeHint.orders;
  }

  static String nextHintKey(NextGradeModel next) => switch (nextHint(next)) {
    NextGradeHint.both => 'grade_next_both',
    NextGradeHint.spend => 'grade_next_spend',
    NextGradeHint.orders => 'grade_next_orders',
  };

  @override
  Future<ApiResult<MyGradeModel>> getMyGrade() =>
      loyaltyRepository.getMyGrade();

  @override
  Future<ApiResult<MileageStatementModel>> getStatement(int page) =>
      loyaltyRepository.getMileage(page, pageSize);
}
