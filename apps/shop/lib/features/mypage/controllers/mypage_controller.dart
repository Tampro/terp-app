import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// P9 my page: frequently bought at the selected store, referral, receipt; and the privacy history (G-12).
class MyPageController extends GetxController {
  final MyPageServiceInterface myPageService;
  final StoreController storeController;

  MyPageController({
    required this.myPageService,
    required this.storeController,
  });

  late final Paginator<FrequentItemModel> frequent = Paginator(_frequentPage);

  Future<ApiResult<IPage<FrequentItemModel>>> _frequentPage(int page) async {
    final storeId = storeController.storeId;
    if (storeId == null) {
      return const ApiResult(statusCode: 200, data: IPage());
    }
    return myPageService.getFrequentItems(storeId, page);
  }

  // ------------------------------------------------------------ referral
  ReferralModel? referral;
  bool referralLoading = false;
  bool referralFailed = false;
  bool applying = false;

  /// Translation key of the last client-side check of the code field.
  String? codeError;

  bool get canApplyCode => myPageService.canApplyCode(referral);

  Future<void> loadReferral() async {
    referralLoading = true;
    referralFailed = false;
    update();
    final r = await myPageService.getReferral();
    referralLoading = false;
    if (r.isSuccess && r.data != null) {
      referral = r.data;
    } else {
      referralFailed = referral == null;
      ApiChecker.checkApi(r);
    }
    update();
  }

  /// Returns true when the code was applied.
  Future<bool> applyCode(String raw) async {
    if (applying) return false;
    codeError = myPageService.validateCode(raw, referral);
    if (codeError != null) {
      update();
      return false;
    }
    applying = true;
    update();
    final r = await myPageService.applyReferral(raw);
    applying = false;
    if (r.isSuccess && r.data != null) {
      referral = r.data;
      showCustomSnackBar('ref_applied'.tr, isError: false);
    } else {
      // MYP_007..010 carry the localized backend message.
      ApiChecker.checkApi(r);
    }
    update();
    return r.isSuccess;
  }

  // ------------------------------------------------------------ privacy history
  List<PrivacyEventModel>? privacy;
  bool privacyLoading = false;
  bool privacyFailed = false;

  Future<void> loadPrivacy() async {
    privacyLoading = true;
    privacyFailed = false;
    update();
    final r = await myPageService.getPrivacyHistory();
    privacyLoading = false;
    if (r.isSuccess) {
      privacy = r.data ?? const [];
    } else {
      privacyFailed = true;
      ApiChecker.checkApi(r);
    }
    update();
  }

  // ------------------------------------------------------------ receipt
  final Map<String, ApiResult<ReceiptModel>> receipts = {};
  final Set<String> receiptLoading = {};

  List<ReceiptRow> receiptRows(ReceiptModel r) => myPageService.receiptRows(r);

  Future<void> loadReceipt(String orderNo) async {
    receiptLoading.add(orderNo);
    update();
    final r = await myPageService.getReceipt(orderNo);
    receiptLoading.remove(orderNo);
    receipts[orderNo] = r;
    update();
  }

  @override
  void onClose() {
    frequent.dispose();
    super.onClose();
  }
}
