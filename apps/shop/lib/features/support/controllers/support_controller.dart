import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/features/support/domain/services/support_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-19 customer centre: the portal (contact, pages) and the FAQ list with keyword search. No login needed.
class SupportController extends GetxController {
  final SupportServiceInterface supportService;
  SupportController({required this.supportService});

  /// null until resolved; [noPortal] when the shop has none.
  String? slug;
  bool noPortal = false;
  bool isLoading = false;
  SupportPortalModel? portal;
  String keyword = '';

  late final Paginator<FaqModel> faqs = Paginator(_faqPage);

  Future<ApiResult<IPage<FaqModel>>> _faqPage(int page) {
    final s = slug;
    if (s == null) return Future.value(const ApiResult(statusCode: 200));
    return supportService.getFaqs(s, keyword, page);
  }

  Future<void> load() async {
    isLoading = true;
    update();
    slug = await supportService.resolveSlug();
    noPortal = slug == null;
    if (slug != null) {
      final r = await supportService.getPortal(slug!);
      portal = r.isSuccess ? r.data : null;
      // SUP_009: the portal was switched off since the home was read.
      if (r.code == 'SUP_009') noPortal = true;
    }
    isLoading = false;
    update();
    if (!noPortal) await faqs.refresh();
  }

  Future<void> search(String text) {
    keyword = text;
    return faqs.refresh();
  }

  @override
  void onClose() {
    faqs.dispose();
    super.onClose();
  }
}
