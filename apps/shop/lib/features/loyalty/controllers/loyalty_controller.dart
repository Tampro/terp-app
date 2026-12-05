import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-14 my grade and points: the grade card, the balance (from the statement's first page) and the paged history.
class LoyaltyController extends GetxController {
  final LoyaltyServiceInterface loyaltyService;
  LoyaltyController({required this.loyaltyService});

  MyGradeModel? grade;
  MileageStatementModel? statement;

  late final Paginator<MileageEntryModel> history = Paginator(_historyPage);

  Future<ApiResult<IPage<MileageEntryModel>>> _historyPage(int page) async {
    final r = await loyaltyService.getStatement(page);
    final data = r.data;
    if (r.isSuccess && page == 0) {
      statement = data;
      update();
    }
    return ApiResult(
      statusCode: r.statusCode,
      result: r.result,
      code: r.code,
      message: r.message,
      errors: r.errors,
      data: data?.toPage(page, loyaltyService.pageSize),
    );
  }

  /// The card is hidden when the grade cannot be read.
  Future<void> getGrade() async {
    final r = await loyaltyService.getMyGrade();
    grade = r.isSuccess ? r.data : null;
    update();
  }

  @override
  void onClose() {
    history.dispose();
    super.onClose();
  }
}
