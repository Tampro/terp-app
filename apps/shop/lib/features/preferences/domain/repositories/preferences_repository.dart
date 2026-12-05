import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/features/preferences/domain/repositories/preferences_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class PreferencesRepository implements PreferencesRepositoryInterface {
  final ApiClient apiClient;
  PreferencesRepository({required this.apiClient});

  static PreferencesModel _parse(dynamic d) => d is Map<String, dynamic>
      ? PreferencesModel.fromJson(d)
      : const PreferencesModel();

  @override
  Future<ApiResult<PreferencesModel>> getPreferences() =>
      apiClient.getData(AppConstants.preferences, parse: _parse);

  @override
  Future<ApiResult<PreferencesModel>> updatePreferences(
    PreferencesUpdate body,
  ) =>
      apiClient.putData(AppConstants.preferences, body.toJson(), parse: _parse);

  @override
  Future<ApiResult<List<ConsentHistoryModel>>> getHistory() =>
      apiClient.getData(
        AppConstants.preferencesHistory,
        parse: (d) => [
          if (d is List)
            for (final e in d)
              if (e is Map<String, dynamic>) ConsentHistoryModel.fromJson(e),
        ],
      );
}
