import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/repositories/notice_repository_interface.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service_interface.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Shop notices (G-06, FR-CS-002). The backend lists only published notices inside their window; the home's pinned
/// notices are kept while the app is open, so [onDisplay] drops those whose window ended since.
class NoticeService implements NoticeServiceInterface {
  /// The home header shows at most this many pinned notices (store-service NoticeService.HOME_PINNED).
  static const int homeMax = 3;

  /// Unknown, unpublished or ended notice.
  static const String notFoundCode = 'STO_047';

  final NoticeRepositoryInterface noticeRepository;
  NoticeService({required this.noticeRepository});

  /// Query of `GET pub('/notices')`: unknown kinds and blank keywords are left out (null = not sent).
  static Map<String, Object?> listQuery(
    int page, {
    String? kind,
    bool? pinned,
    String? keyword,
    int size = AppConstants.pageSize,
  }) {
    final k = keyword?.trim();
    return {
      'kind': NoticeKind.values.contains(kind) ? kind : null,
      'pinned': pinned?.toString(),
      'keyword': k == null || k.isEmpty ? null : k,
      'page': page,
      'size': size,
    };
  }

  /// Still inside its window at [now] (posted, not ended).
  static bool onDisplay(NoticeModel n, DateTime now) {
    final posted = DateTime.tryParse(n.postedAt ?? '');
    final ends = DateTime.tryParse(n.endsAt ?? '');
    return (posted == null || !now.isBefore(posted)) &&
        (ends == null || now.isBefore(ends));
  }

  /// The home's notices still on display, at most [homeMax].
  static List<NoticeModel> forHome(List<NoticeModel> notices, DateTime now) =>
      notices.where((n) => onDisplay(n, now)).take(homeMax).toList();

  /// Date shown on a notice row (Asia/Seoul).
  static String postedLabel(NoticeModel n) =>
      DateConverterHelper.dateToDisplay(n.postedAt);

  @override
  Future<ApiResult<IPage<NoticeModel>>> getNotices(
    int page, {
    String? kind,
    String? keyword,
  }) => noticeRepository.getNotices(
    listQuery(page, kind: kind, keyword: keyword),
  );

  @override
  Future<ApiResult<NoticeModel>> getNotice(String id) =>
      noticeRepository.getNotice(id);
}
