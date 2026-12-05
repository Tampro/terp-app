import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/features/preferences/domain/services/preferences_service_interface.dart';

/// AP-04 notification settings and the consent history. Switches change at once and roll back when the PUT fails.
class PreferencesController extends GetxController {
  final PreferencesServiceInterface preferencesService;
  PreferencesController({required this.preferencesService});

  PreferencesModel? preferences;
  bool isLoading = false;
  bool loadFailed = false;
  bool isSaving = false;

  List<ConsentHistoryModel>? history;
  bool historyLoading = false;
  bool historyFailed = false;

  Future<void> load() async {
    isLoading = true;
    loadFailed = false;
    update();
    final r = await preferencesService.getPreferences();
    isLoading = false;
    if (r.isSuccess) {
      preferences = r.data;
    } else {
      loadFailed = preferences == null;
      ApiChecker.checkApi(r);
    }
    update();
  }

  Future<void> setMarketing(bool agreed) async {
    final current = preferences;
    if (current == null) return;
    await _save(current, preferencesService.withMarketing(current, agreed));
  }

  Future<void> setPushMarketing(bool on) async {
    final current = preferences;
    if (current == null) return;
    final next = preferencesService.withPushMarketing(current, on);
    if (next != null) await _save(current, next);
  }

  Future<void> _save(PreferencesModel previous, PreferencesModel next) async {
    if (isSaving) return;
    isSaving = true;
    preferences = next;
    update();
    final r = await preferencesService.save(next);
    isSaving = false;
    if (r.isSuccess && r.data != null) {
      preferences = r.data;
      history = null; // a change appends history rows
    } else {
      preferences = previous;
      ApiChecker.checkApi(r);
    }
    update();
  }

  Future<void> loadHistory() async {
    historyLoading = true;
    historyFailed = false;
    update();
    final r = await preferencesService.getHistory();
    historyLoading = false;
    if (r.isSuccess) {
      history = r.data ?? const [];
    } else {
      historyFailed = true;
      ApiChecker.checkApi(r);
    }
    update();
  }
}
