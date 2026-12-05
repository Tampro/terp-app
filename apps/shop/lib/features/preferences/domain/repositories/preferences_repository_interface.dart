import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';

abstract class PreferencesRepositoryInterface {
  Future<ApiResult<PreferencesModel>> getPreferences();
  Future<ApiResult<PreferencesModel>> updatePreferences(PreferencesUpdate body);
  Future<ApiResult<List<ConsentHistoryModel>>> getHistory();
}
