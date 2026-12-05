import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';

abstract class PreferencesServiceInterface {
  Future<ApiResult<PreferencesModel>> getPreferences();
  Future<ApiResult<List<ConsentHistoryModel>>> getHistory();

  /// The preferences after switching marketing consent: turning it off also turns advertising push off.
  PreferencesModel withMarketing(PreferencesModel current, bool agreed);

  /// The preferences after switching advertising push, or null when that is not allowed (push needs consent, MEM_011).
  PreferencesModel? withPushMarketing(PreferencesModel current, bool on);

  /// Sends [next] as the full replacement (PUT).
  Future<ApiResult<PreferencesModel>> save(PreferencesModel next);
}
