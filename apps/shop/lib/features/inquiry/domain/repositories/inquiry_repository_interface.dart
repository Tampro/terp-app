import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';

abstract class InquiryRepositoryInterface {
  Future<ApiResult<InquiryModel>> ask(AskInquiryBody body);
  Future<ApiResult<IPage<InquiryModel>>> getMine(int page, int size);
  Future<ApiResult<InquiryModel>> get(String id);
  Future<ApiResult<dynamic>> delete(String id);
  Future<ApiResult<InquiryModel>> edit(String id, EditInquiryBody body);
  Future<ApiResult<InquiryModel>> addPhoto(String id, PhotoUpload photo);
  Future<ApiResult<InquiryModel>> deletePhoto(String id, String photoId);
  Future<ApiResult<IPage<QuestionModel>>> getItemQuestions(
    String itemId,
    int page,
    int size,
  );
}
