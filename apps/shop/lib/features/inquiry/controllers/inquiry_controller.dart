import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';
import 'package:image_picker/image_picker.dart';

/// C-13 my questions (paged), one question's detail, asking, editing, photos and deleting.
class InquiryController extends GetxController {
  final InquiryServiceInterface inquiryService;
  InquiryController({required this.inquiryService});

  late final Paginator<InquiryModel> mine = Paginator(inquiryService.getMine);

  InquiryModel? inquiry;
  ApiResult<dynamic>? error;
  bool isLoading = false;
  bool isSubmitting = false;
  bool isDeleting = false;
  bool isPhotoBusy = false;

  /// Photos picked on the ask screen, uploaded once the question exists.
  final List<PhotoUpload> pendingPhotos = [];

  final ImagePicker _picker = ImagePicker();

  /// Camera or gallery; downscaled on the device so a photo stays well under the 10 MB limit. Null when cancelled
  /// or the picker failed (no permission, no camera).
  Future<PhotoUpload?> pickPhoto(ImageSource source) async {
    try {
      final f = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      if (f == null) return null;
      return PhotoUpload(bytes: await f.readAsBytes(), fileName: f.name);
    } catch (_) {
      showCustomSnackBar('iq_photo_pick_failed'.tr);
      return null;
    }
  }

  void _showRefusal(ApiResult<dynamic> r) {
    if (r.code == InquiryService.localProblemCode) {
      showCustomSnackBar(
        r.message?.trParams({
          'max': '${InquiryService.maxPhotos}',
          'mb': '${InquiryService.maxPhotoBytes ~/ (1024 * 1024)}',
        }),
      );
    } else {
      ApiChecker.checkApi(r);
    }
  }

  /// Adds to [pendingPhotos] after the local checks.
  Future<void> addPendingPhoto(ImageSource source) async {
    final photo = await pickPhoto(source);
    if (photo == null) return;
    final p = InquiryService.photoProblem(photo, pendingPhotos.length);
    if (p != null) {
      _showRefusal(
        ApiResult<dynamic>(
          statusCode: 400,
          result: false,
          code: InquiryService.localProblemCode,
          message: p,
        ),
      );
      return;
    }
    pendingPhotos.add(photo);
    update();
  }

  void removePendingPhoto(int index) {
    pendingPhotos.removeAt(index);
    update();
  }

  /// Picks and uploads a photo to the open question in [inquiry].
  Future<void> addPhoto(ImageSource source) async {
    final q = inquiry;
    if (q?.id == null || isPhotoBusy) return;
    final photo = await pickPhoto(source);
    if (photo == null) return;
    isPhotoBusy = true;
    update();
    final r = await inquiryService.addPhoto(
      q!.id!,
      photo,
      current: q.photos.length,
    );
    isPhotoBusy = false;
    if (r.isSuccess && r.data != null) inquiry = r.data;
    update();
    if (!r.isSuccess) _showRefusal(r);
  }

  Future<void> deletePhoto(String photoId) async {
    final q = inquiry;
    if (q?.id == null || isPhotoBusy) return;
    isPhotoBusy = true;
    update();
    final r = await inquiryService.deletePhoto(q!.id!, photoId);
    isPhotoBusy = false;
    if (r.isSuccess && r.data != null) inquiry = r.data;
    update();
    if (!r.isSuccess) ApiChecker.checkApi(r);
  }

  /// True when saved; [inquiry] then holds the new version.
  Future<bool> edit(EditInquiryBody body) async {
    final id = inquiry?.id;
    if (id == null || isSubmitting) return false;
    isSubmitting = true;
    update();
    final r = await inquiryService.edit(id, body);
    isSubmitting = false;
    if (r.isSuccess && r.data != null) inquiry = r.data;
    update();
    if (!r.isSuccess) {
      _showRefusal(r);
      return false;
    }
    if (mine.items != null) mine.refresh();
    return true;
  }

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

  /// True when sent; then uploads [pendingPhotos] one by one (a failed photo is reported, the question stays).
  Future<bool> ask(AskInquiryBody body) async {
    if (isSubmitting) return false;
    isSubmitting = true;
    update();
    final r = await inquiryService.ask(body);
    if (!r.isSuccess) {
      isSubmitting = false;
      update();
      _showRefusal(r);
      return false;
    }
    final id = r.data?.id;
    if (id != null) {
      var count = 0;
      for (final photo in List.of(pendingPhotos)) {
        final up = await inquiryService.addPhoto(id, photo, current: count);
        if (up.isSuccess) {
          count++;
        } else {
          _showRefusal(up);
          break;
        }
      }
    }
    pendingPhotos.clear();
    isSubmitting = false;
    update();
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
