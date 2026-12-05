import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/features/aftersale/controllers/aftersale_controller.dart';
import 'package:homeplus_express/features/app_version/controllers/app_version_controller.dart';
import 'package:homeplus_express/features/app_version/domain/repositories/app_version_repository.dart';
import 'package:homeplus_express/features/app_version/domain/repositories/app_version_repository_interface.dart';
import 'package:homeplus_express/features/app_version/domain/services/app_version_service.dart';
import 'package:homeplus_express/features/app_version/domain/services/app_version_service_interface.dart';
import 'package:homeplus_express/features/mypage/controllers/mypage_controller.dart';
import 'package:homeplus_express/features/mypage/controllers/restock_controller.dart';
import 'package:homeplus_express/features/mypage/controllers/wishlist_controller.dart';
import 'package:homeplus_express/features/mypage/domain/repositories/mypage_repository.dart';
import 'package:homeplus_express/features/mypage/domain/repositories/mypage_repository_interface.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service.dart';
import 'package:homeplus_express/features/mypage/domain/services/mypage_service_interface.dart';
import 'package:homeplus_express/features/preferences/controllers/preferences_controller.dart';
import 'package:homeplus_express/features/preferences/domain/repositories/preferences_repository.dart';
import 'package:homeplus_express/features/preferences/domain/repositories/preferences_repository_interface.dart';
import 'package:homeplus_express/features/preferences/domain/services/preferences_service.dart';
import 'package:homeplus_express/features/preferences/domain/services/preferences_service_interface.dart';
import 'package:homeplus_express/features/aftersale/domain/repositories/aftersale_repository.dart';
import 'package:homeplus_express/features/aftersale/domain/repositories/aftersale_repository_interface.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service_interface.dart';
import 'package:homeplus_express/features/inquiry/controllers/inquiry_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/repositories/inquiry_repository.dart';
import 'package:homeplus_express/features/inquiry/domain/repositories/inquiry_repository_interface.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/features/loyalty/controllers/loyalty_controller.dart';
import 'package:homeplus_express/features/loyalty/domain/repositories/loyalty_repository.dart';
import 'package:homeplus_express/features/loyalty/domain/repositories/loyalty_repository_interface.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service_interface.dart';
import 'package:homeplus_express/features/review/controllers/review_controller.dart';
import 'package:homeplus_express/features/review/domain/repositories/review_repository.dart';
import 'package:homeplus_express/features/review/domain/repositories/review_repository_interface.dart';
import 'package:homeplus_express/features/review/domain/services/review_service.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/features/inbox/controllers/inbox_controller.dart';
import 'package:homeplus_express/features/inbox/domain/repositories/inbox_repository.dart';
import 'package:homeplus_express/features/inbox/domain/repositories/inbox_repository_interface.dart';
import 'package:homeplus_express/features/inbox/domain/services/inbox_service.dart';
import 'package:homeplus_express/features/inbox/domain/services/inbox_service_interface.dart';
import 'package:homeplus_express/features/notice/controllers/notice_controller.dart';
import 'package:homeplus_express/features/notice/domain/repositories/notice_repository.dart';
import 'package:homeplus_express/features/notice/domain/repositories/notice_repository_interface.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service_interface.dart';
import 'package:homeplus_express/features/support/controllers/support_controller.dart';
import 'package:homeplus_express/features/support/domain/repositories/support_repository.dart';
import 'package:homeplus_express/features/support/domain/repositories/support_repository_interface.dart';
import 'package:homeplus_express/features/support/domain/services/support_service.dart';
import 'package:homeplus_express/features/support/domain/services/support_service_interface.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service_interface.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/address/domain/repositories/address_repository.dart';
import 'package:homeplus_express/features/address/domain/repositories/address_repository_interface.dart';
import 'package:homeplus_express/features/address/domain/services/address_service.dart';
import 'package:homeplus_express/features/address/domain/services/address_service_interface.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/cart/domain/repositories/cart_repository.dart';
import 'package:homeplus_express/features/cart/domain/repositories/cart_repository_interface.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service_interface.dart';
import 'package:homeplus_express/features/checkout/controllers/checkout_controller.dart';
import 'package:homeplus_express/features/coupon/controllers/coupon_controller.dart';
import 'package:homeplus_express/features/coupon/domain/repositories/coupon_repository.dart';
import 'package:homeplus_express/features/coupon/domain/repositories/coupon_repository_interface.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service.dart';
import 'package:homeplus_express/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:homeplus_express/features/order/controllers/order_controller.dart';
import 'package:homeplus_express/features/order/domain/repositories/order_repository.dart';
import 'package:homeplus_express/features/order/domain/repositories/order_repository_interface.dart';
import 'package:homeplus_express/features/order/domain/services/order_service.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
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

  // App version (AP-06): checked by the splash; kept for the account footer
  Get.lazyPut<AppVersionRepositoryInterface>(
    () => AppVersionRepository(
      apiClient: Get.find(),
      sharedPreferences: Get.find(),
    ),
    fenix: true,
  );
  Get.lazyPut<AppVersionServiceInterface>(
    () => AppVersionService(appVersionRepository: Get.find()),
    fenix: true,
  );
  Get.put(AppVersionController(appVersionService: Get.find()), permanent: true);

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

  // Address (needs the store: choosing an address selects its serving store)
  Get.lazyPut<AddressRepositoryInterface>(
    () => AddressRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<AddressServiceInterface>(
    () => AddressService(
      addressRepository: Get.find(),
      locationProvider: const GeolocatorLocationProvider(),
    ),
    fenix: true,
  );
  // Kept for the app's life: the store screen, checkout and the address screens share its list.
  Get.put(
    AddressController(addressService: Get.find(), storeController: Get.find()),
    permanent: true,
  );

  // Cart
  Get.lazyPut<CartRepositoryInterface>(
    () => CartRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<CartServiceInterface>(
    () => CartService(cartRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => CartController(
      cartService: Get.find(),
      storeController: Get.find(),
      authController: Get.find(),
    ),
    fenix: true,
  );

  // Order
  Get.lazyPut<OrderRepositoryInterface>(
    () => OrderRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<OrderServiceInterface>(
    () => OrderService(orderRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => OrderController(orderService: Get.find()), fenix: true);

  // Checkout (cart preview + order)
  Get.lazyPut(
    () => CheckoutController(
      cartService: Get.find(),
      orderService: Get.find(),
      storeController: Get.find(),
      addressController: Get.find(),
      authController: Get.find(),
    ),
    fenix: true,
  );

  // Coupon wallet
  Get.lazyPut<CouponRepositoryInterface>(
    () => CouponRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<CouponServiceInterface>(
    () => CouponService(couponRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => CouponController(couponService: Get.find()), fenix: true);

  // Grade and points
  Get.lazyPut<LoyaltyRepositoryInterface>(
    () => LoyaltyRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<LoyaltyServiceInterface>(
    () => LoyaltyService(loyaltyRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => LoyaltyController(loyaltyService: Get.find()), fenix: true);

  // Returns and exchanges
  Get.lazyPut<AftersaleRepositoryInterface>(
    () => AftersaleRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<AftersaleServiceInterface>(
    () => AftersaleService(aftersaleRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => AftersaleController(
      aftersaleService: Get.find(),
      orderService: Get.find(),
    ),
    fenix: true,
  );

  // Reviews
  Get.lazyPut<ReviewRepositoryInterface>(
    () => ReviewRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<ReviewServiceInterface>(
    () => ReviewService(reviewRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => ReviewController(reviewService: Get.find()), fenix: true);

  // Questions (1:1 and product Q&A)
  Get.lazyPut<InquiryRepositoryInterface>(
    () => InquiryRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<InquiryServiceInterface>(
    () => InquiryService(inquiryRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => InquiryController(inquiryService: Get.find()), fenix: true);

  // Notification preferences (AP-04)
  Get.lazyPut<PreferencesRepositoryInterface>(
    () => PreferencesRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<PreferencesServiceInterface>(
    () => PreferencesService(preferencesRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => PreferencesController(preferencesService: Get.find()),
    fenix: true,
  );

  // My page (P9): wishlist, frequently bought, restock alerts, referral, receipt; privacy history (G-12)
  Get.lazyPut<MyPageRepositoryInterface>(
    () => MyPageRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<MyPageServiceInterface>(
    () => MyPageService(myPageRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(
    () => WishlistController(
      myPageService: Get.find(),
      authController: Get.find(),
      storeController: Get.find(),
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => RestockController(
      myPageService: Get.find(),
      authController: Get.find(),
    ),
    fenix: true,
  );
  Get.lazyPut(
    () => MyPageController(
      myPageService: Get.find(),
      storeController: Get.find(),
    ),
    fenix: true,
  );

  // Customer centre (public support portal; slug from the storefront home)
  Get.lazyPut<SupportRepositoryInterface>(
    () => SupportRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<SupportServiceInterface>(
    () => SupportService(
      supportRepository: Get.find(),
      slugSource: () async {
        final loaded = Get.find<HomeController>().home;
        if (loaded != null) return loaded.supportSlug;
        final r = await Get.find<HomeServiceInterface>().getHome();
        return r.data?.supportSlug;
      },
    ),
    fenix: true,
  );
  Get.lazyPut(() => SupportController(supportService: Get.find()), fenix: true);

  // Shop notices (public, G-06)
  Get.lazyPut<NoticeRepositoryInterface>(
    () => NoticeRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<NoticeServiceInterface>(
    () => NoticeService(noticeRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => NoticeController(noticeService: Get.find()), fenix: true);

  // Customer inbox (AP-02)
  Get.lazyPut<InboxRepositoryInterface>(
    () => InboxRepository(apiClient: Get.find()),
    fenix: true,
  );
  Get.lazyPut<InboxServiceInterface>(
    () => InboxService(inboxRepository: Get.find()),
    fenix: true,
  );
  Get.lazyPut(() => InboxController(inboxService: Get.find()), fenix: true);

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
