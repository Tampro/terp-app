import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/repositories/inquiry_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class InquiryRepository implements InquiryRepositoryInterface {
  final ApiClient apiClient;
  InquiryRepository({required this.apiClient});

  static InquiryModel _inquiry(dynamic d) => d is Map<String, dynamic>
      ? InquiryModel.fromJson(d)
      : const InquiryModel();

  @override
  Future<ApiResult<InquiryModel>> ask(AskInquiryBody body) => apiClient
      .postData(AppConstants.inquiries, body.toJson(), parse: _inquiry);

  @override
  Future<ApiResult<IPage<InquiryModel>>> getMine(int page, int size) =>
      apiClient.getData(
        AppConstants.inquiries,
        query: {'page': page, 'size': size},
        parse: InquiryModel.pageFromJson,
      );

  @override
  Future<ApiResult<InquiryModel>> get(String id) =>
      apiClient.getData(AppConstants.inquiry(id), parse: _inquiry);

  @override
  Future<ApiResult<dynamic>> delete(String id) =>
      apiClient.deleteData(AppConstants.inquiry(id));

  @override
  Future<ApiResult<InquiryModel>> edit(String id, EditInquiryBody body) =>
      apiClient.putData(
        AppConstants.inquiry(id),
        body.toJson(),
        parse: _inquiry,
      );

  @override
  Future<ApiResult<InquiryModel>> addPhoto(String id, PhotoUpload photo) =>
      apiClient.postMultipart(
        AppConstants.inquiryPhotos(id),
        field: 'file',
        bytes: photo.bytes,
        fileName: photo.fileName,
        contentType: photo.contentType,
        parse: _inquiry,
      );

  @override
  Future<ApiResult<InquiryModel>> deletePhoto(String id, String photoId) =>
      apiClient.deleteData(
        AppConstants.inquiryPhoto(id, photoId),
        parse: _inquiry,
      );

  /// Token sent when there is one, so my own secret questions come back in full.
  @override
  Future<ApiResult<IPage<QuestionModel>>> getItemQuestions(
    String itemId,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.itemQuestions(itemId),
    query: {'page': page, 'size': size},
    parse: QuestionModel.pageFromJson,
  );
}
