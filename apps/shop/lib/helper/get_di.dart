import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service_interface.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/item/controllers/item_controller.dart';
import 'package:homeplus_express/features/item/domain/repositories/item_repository.dart';
import 'package:homeplus_express/features/item/domain/repositories/item_repository_interface.dart';
import 'package:homeplus_express/features/item/domain/services/item_service.dart';
import 'package:homeplus_express/features/item/domain/services/item_service_interface.dart';
import 'package:homeplus_express/features/search/controllers/search_controller.dart';
import 'package:homeplus_express/features/search/domain/repositories/search_repository.dart';
import 'package:homeplus_express/features/search/domain/repositories/search_repository_interface.dart';
import 'package:homeplus_express/features/search/domain/services/search_service.dart';
import 'package:homeplus_express/features/search/domain/services/search_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';
import 'package:homeplus_express/features/store/domain/services/store_service.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';
import 'package:homeplus_express/features/category/controllers/category_controller.dart';
import 'package:homeplus_express/features/category/domain/repositories/category_repository.dart';
import 'package:homeplus_express/features/category/domain/repositories/category_repository_interface.dart';
import 'package:homeplus_express/features/category/domain/services/category_service.dart';
import 'package:homeplus_express/features/category/domain/services/category_service_interface.dart';
import 'package:homeplus_express/features/home/controllers/home_controller.dart';
import 'package:homeplus_express/features/home/domain/repositories/home_repository.dart';
import 'package:homeplus_express/features/home/domain/repositories/home_repository_interface.dart';
import 'package:homeplus_express/features/home/domain/services/home_service.dart';
import 'package:homeplus_express/features/home/domain/services/home_service_interface.dart';
import 'package:homeplus_express/features/language/controllers/language_controller.dart';
import 'package:homeplus_express/features/language/domain/repositories/language_repository.dart';
import 'package:homeplus_express/features/language/domain/repositories/language_repository_interface.dart';
import 'package:homeplus_express/features/language/domain/services/language_service.dart';
import 'package:homeplus_express/features/language/domain/services/language_service_interface.dart';
import 'package:homeplus_express/features/splash/controllers/splash_controller.dart';
import 'package:homeplus_express/features/splash/domain/repositories/splash_repository.dart';
import 'package:homeplus_express/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:homeplus_express/features/splash/domain/services/splash_service.dart';
import 'package:homeplus_express/features/splash/domain/services/splash_service_interface.dart';
import 'package:homeplus_express/theme/theme_controller.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/messages.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Registers core services then, per feature, repository → service → controller. Returns the translations.
Future<Map<String, Map<String, String>>> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  Get.lazyPut(() => sharedPreferences, fenix: true);

  final httpClient = http.Client();
  final apiClient = Get.put(
    ApiClient(
      baseUrl: AppConstants.apiUrl,
      tokenStorage: SecureTokenStorage(
        const FlutterSecureStorage(),
        key: AppConstants.tokensKey,
      ),
      refresher: keycloakRefresher(
        client: httpClient,
        tokenEndpoint: AppConstants.tokenEndpoint,
        clientId: AppConstants.clientId,
      ),
      client: httpClient,
      timezone: await _timezone(),
    ),
    permanent: true,
  );
  apiClient.onSessionExpired = () =>
      Get.find<AuthController>().onSessionExpired();

  Get.put(ThemeController(), permanent: true);

  // Language
  Get.lazyPut<LanguageRepositoryInterface>(
    () => LanguageRepository(sharedPreferences: Get.find()),
    fenix: true,
  );
  Get.lazyPut<LanguageServiceInterface>(
    () => LanguageService(languageRepository: Get.find()),
    fenix: true,
  );
  Get.put(
    LanguageController(languageService: Get.find(), apiClient: apiClient),
    permanent: true,
  );

  // Splash
  Get.lazyPut<SplashRepositoryInterface>(
    () => SplashRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<SplashServiceInterface>(
    () => SplashService(splashRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => SplashController(splashService: Get.find()), fenix: true);

  // Auth
  Get.lazyPut<AuthRepositoryInterface>(
    () =>
        AuthRepository(apiClient: Get.find(), appAuth: const FlutterAppAuth()),
    fenix: true,
  );
  Get.lazyPut<AuthServiceInterface>(
    () => AuthService(authRepository: Get.find()),
    fenix: true,
  );
  Get.put(AuthController(authService: Get.find()), permanent: true);

  // Store (before home: the selected store drives home, catalog and search)
  Get.lazyPut<StoreRepositoryInterface>(
    () => StoreRepository(apiClient: Get.find(), sharedPreferences: Get.find()),
    fenix: true,
  );
  Get.lazyPut<StoreServiceInterface>(
    () => StoreService(
      storeRepository: Get.find(),
      locationProvider: const GeolocatorLocationProvider(),
    ),
    fenix: true,
  );
  Get.put(StoreController(storeService: Get.find()), permanent: true);

  // Home
  Get.lazyPut<HomeRepositoryInterface>(
    () => HomeRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<HomeServiceInterface>(
    () => HomeService(homeRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => HomeController(homeService: Get.find(), storeController: Get.find()),
    fenix: true,
  );

  // Category
  Get.lazyPut<CategoryRepositoryInterface>(
    () => CategoryRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<CategoryServiceInterface>(
    () => CategoryService(categoryRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => CategoryController(categoryService: Get.find()),
    fenix: true,
  );

  // Item (catalog, item detail, recently viewed)
  Get.lazyPut<ItemRepositoryInterface>(
    () => ItemRepository(apiClient: Get.find(), sharedPreferences: Get.find()),
    fenix: true,
  );
  Get.lazyPut<ItemServiceInterface>(
    () => ItemService(itemRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => ItemController(itemService: Get.find()), fenix: true);

  // Search
  Get.lazyPut<SearchRepositoryInterface>(
    () =>
        SearchRepository(apiClient: Get.find(), sharedPreferences: Get.find()),
    fenix: true,
  );
  Get.lazyPut<SearchServiceInterface>(
    () => SearchService(searchRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => ShopSearchController(
      searchService: Get.find(),
      storeController: Get.find(),
    ),
    fenix: true,
  );

  // Cart: placeholder until the cart batch (keeps the addToCart API).
  Get.lazyPut(() => CartController(), fenix: true);

  return Messages.load();
}

/// IANA zone for X-Client-Timezone; the shop is in Korea when the platform cannot tell.
Future<String> _timezone() async {
  try {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    return 'Asia/Seoul';
  }
}
