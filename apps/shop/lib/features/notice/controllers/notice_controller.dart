import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// Shop notices (G-06): the paged list with a kind filter and one notice's detail. No login needed.
class NoticeController extends GetxController {
  final NoticeServiceInterface noticeService;
  NoticeController({required this.noticeService});

  /// null = all kinds.
  String? kind;

  late final Paginator<NoticeModel> notices = Paginator(_page);

  NoticeModel? detail;
  bool detailLoading = false;
  ApiResult<dynamic>? detailError;

  Future<ApiResult<IPage<NoticeModel>>> _page(int page) =>
      noticeService.getNotices(page, kind: kind);

  Future<void> setKind(String? value) {
    kind = value;
    update();
    return notices.refresh();
  }

  Future<void> loadDetail(String id) async {
    detail = null;
    detailError = null;
    detailLoading = true;
    update();
    final result = await noticeService.getNotice(id);
    detailLoading = false;
    if (result.isSuccess) {
      detail = result.data;
    } else {
      detailError = result;
    }
    update();
  }

  @override
  void onClose() {
    notices.dispose();
    super.onClose();
  }
}
