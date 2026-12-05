import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';

abstract class NoticeServiceInterface {
  /// One page of notices on display, pinned first then newest; [kind] null = all, [keyword] trimmed.
  Future<ApiResult<IPage<NoticeModel>>> getNotices(
    int page, {
    String? kind,
    String? keyword,
  });

  /// One notice with its body; 404 STO_047 once unpublished or outside its window.
  Future<ApiResult<NoticeModel>> getNotice(String id);
}
