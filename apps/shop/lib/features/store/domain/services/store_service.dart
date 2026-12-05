import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';

class StoreService implements StoreServiceInterface {
  /// No store delivers to this point.
  static const String noServingCode = 'STO_010';

  final StoreRepositoryInterface storeRepository;
  final LocationProviderInterface locationProvider;
  StoreService({required this.storeRepository, required this.locationProvider});

  @override
  SelectedStoreModel? getSelectedStore() => storeRepository.getSelectedStore();

  @override
  Future<void> saveSelectedStore(SelectedStoreModel? store) =>
      storeRepository.saveSelectedStore(store);

  @override
  Future<StoreResolveOutcome> resolveFromLocation() async {
    final position = await locationProvider.currentPosition();
    if (position.denied) {
      return const StoreResolveOutcome(StoreResolveStatus.denied);
    }
    if (!position.hasFix) {
      return const StoreResolveOutcome(StoreResolveStatus.locationFailed);
    }
    final result = await storeRepository.resolve(position.lat!, position.lon!);
    if (!result.isSuccess) {
      return result.code == noServingCode
          ? const StoreResolveOutcome(StoreResolveStatus.noServing)
          : StoreResolveOutcome(StoreResolveStatus.error, error: result);
    }
    final store = result.data?.store;
    final id = store?.id;
    if (id == null || id.isEmpty) {
      return const StoreResolveOutcome(StoreResolveStatus.noServing);
    }
    return StoreResolveOutcome(
      StoreResolveStatus.selected,
      store: SelectedStoreModel(
        id: id,
        name: store?.name,
        orderableNow: result.data!.orderableNow,
        opensAt: result.data!.opensAt,
        source: 'location',
      ),
    );
  }
}
