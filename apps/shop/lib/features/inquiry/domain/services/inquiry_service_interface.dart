import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';

abstract class InquiryServiceInterface {
  /// Checked first (see [InquiryService.problem]); a refusal is [InquiryService.localProblemCode] with the i18n key in
  /// message.
  Future<ApiResult<InquiryModel>> ask(AskInquiryBody body);
  Future<ApiResult<IPage<InquiryModel>>> getMine(int page);
  Future<ApiResult<InquiryModel>> get(String id);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<IPage<QuestionModel>>> getItemQuestions(
    String itemId,
    int page, {
    int? size,
  });
}
