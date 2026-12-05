import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';

abstract class NoticeRepositoryInterface {
  /// [query]: kind, pinned, keyword, page, size (null values are left out).
  Future<ApiResult<IPage<NoticeModel>>> getNotices(Map<String, Object?> query);
  Future<ApiResult<NoticeModel>> getNotice(String id);
}
