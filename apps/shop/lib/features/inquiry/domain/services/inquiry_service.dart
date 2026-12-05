import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/repositories/inquiry_repository_interface.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// C-13 questions (order-service CustomerInquiryController). Delete only while OPEN (INQ_002), at most 20 open
/// (INQ_003), banned words (INQ_011). Photo upload and editing exist on the backend but are not offered here yet.
class InquiryService implements InquiryServiceInterface {
  static const int titleMax = 100;
  static const int bodyMax = 2000;
  static const int productBodyMax = 1000;
  static const String localProblemCode = 'APP_VALIDATION';

  final InquiryRepositoryInterface inquiryRepository;
  InquiryService({required this.inquiryRepository});

  static int maxBody(InquiryKind kind) =>
      kind == InquiryKind.product ? productBodyMax : bodyMax;

  /// i18n key of what is missing, or null.
  static String? problem(AskInquiryBody b) {
    final body = b.body.trim();
    if (body.isEmpty || body.length > maxBody(b.kind)) return 'iq_fill_all';
    if (b.kind == InquiryKind.oneToOne) {
      final title = b.title?.trim() ?? '';
      if (b.category == null || title.isEmpty || title.length > titleMax) {
        return 'iq_fill_all';
      }
    } else if ((b.storeId?.trim().isEmpty ?? true) ||
        (b.itemId?.trim().isEmpty ?? true)) {
      return 'iq_fill_all';
    }
    return null;
  }

  @override
  Future<ApiResult<InquiryModel>> ask(AskInquiryBody body) async {
    final p = problem(body);
    if (p != null) {
      return ApiResult(
        statusCode: 400,
        result: false,
        code: localProblemCode,
        message: p,
      );
    }
    return inquiryRepository.ask(body);
  }

  @override
  Future<ApiResult<IPage<InquiryModel>>> getMine(int page) =>
      inquiryRepository.getMine(page, AppConstants.pageSize);

  @override
  Future<ApiResult<InquiryModel>> get(String id) => inquiryRepository.get(id);

  @override
  Future<ApiResult<dynamic>> delete(String id) => inquiryRepository.delete(id);

  @override
  Future<ApiResult<IPage<QuestionModel>>> getItemQuestions(
    String itemId,
    int page, {
    int? size,
  }) => inquiryRepository.getItemQuestions(
    itemId,
    page,
    size ?? AppConstants.pageSize,
  );
}
