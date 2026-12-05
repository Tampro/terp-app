import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// C-13 my questions (paged), one question's detail, asking and deleting.
class InquiryController extends GetxController {
  final InquiryServiceInterface inquiryService;
  InquiryController({required this.inquiryService});

  late final Paginator<InquiryModel> mine = Paginator(inquiryService.getMine);

  InquiryModel? inquiry;
  ApiResult<dynamic>? error;
  bool isLoading = false;
  bool isSubmitting = false;
  bool isDeleting = false;

  Future<void> getInquiry(String id) async {
    if (inquiry?.id != id) inquiry = null;
    isLoading = true;
    error = null;
    update();
    final r = await inquiryService.get(id);
    isLoading = false;
    if (r.isSuccess) {
      inquiry = r.data;
    } else {
      error = r;
    }
    update();
  }

  /// True when sent.
  Future<bool> ask(AskInquiryBody body) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    update();
    final r = await inquiryService.ask(body);
    isSubmitting = false;
    update();
    if (!r.isSuccess) {
      if (r.code == InquiryService.localProblemCode) {
        showCustomSnackBar(r.message?.tr);
      } else {
        ApiChecker.checkApi(r);
      }
      return false;
    }
    if (mine.items != null) mine.refresh();
    return true;
  }

  /// True when deleted.
  Future<bool> delete(String id) async {
    if (isDeleting) return false;
    isDeleting = true;
    update();
    final r = await inquiryService.delete(id);
    isDeleting = false;
    update();
    if (!r.isSuccess) {
      ApiChecker.checkApi(r);
      return false;
    }
    if (mine.items != null) mine.refresh();
    return true;
  }

  @override
  void onClose() {
    mine.dispose();
    super.onClose();
  }
}
