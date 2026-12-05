import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/features/preferences/domain/repositories/preferences_repository_interface.dart';
import 'package:homeplus_express/features/preferences/domain/services/preferences_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// AP-04 notification preferences: order push always on, marketing consent and advertising push as two opt-ins.
class PreferencesService implements PreferencesServiceInterface {
  final PreferencesRepositoryInterface preferencesRepository;
  final String marketingVersion;
  PreferencesService({
    required this.preferencesRepository,
    this.marketingVersion = AppConstants.marketingVersion,
  });

  @override
  Future<ApiResult<PreferencesModel>> getPreferences() =>
      preferencesRepository.getPreferences();

  @override
  Future<ApiResult<List<ConsentHistoryModel>>> getHistory() =>
      preferencesRepository.getHistory();

  @override
  PreferencesModel withMarketing(PreferencesModel current, bool agreed) =>
      current.copyWith(
        marketingAgreed: agreed,
        pushMarketing: agreed ? current.pushMarketing : false,
      );

  @override
  PreferencesModel? withPushMarketing(PreferencesModel current, bool on) =>
      on && !current.marketingAgreed
      ? null
      : current.copyWith(pushMarketing: on);

  /// The PUT body for [next]; advertising push is never sent without consent.
  PreferencesUpdate buildUpdate(PreferencesModel next) => PreferencesUpdate(
    marketingAgreed: next.marketingAgreed,
    pushMarketing: next.marketingAgreed && next.pushMarketing,
    marketingVersion: marketingVersion,
  );

  @override
  Future<ApiResult<PreferencesModel>> save(PreferencesModel next) =>
      preferencesRepository.updatePreferences(buildUpdate(next));
}
