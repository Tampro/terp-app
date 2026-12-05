import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/features/home/domain/repositories/home_repository_interface.dart';
import 'package:homeplus_express/features/home/domain/services/home_service_interface.dart';

class HomeService implements HomeServiceInterface {
  final HomeRepositoryInterface homeRepository;
  HomeService({required this.homeRepository});

  /// Theme items come only with [storeId] (the selected store).
  @override
  Future<ApiResult<HomeModel>> getHome({String? storeId}) =>
      homeRepository.getHome(storeId: storeId);
}
