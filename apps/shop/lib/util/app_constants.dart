/// Build-time configuration (`--dart-define-from-file=env/<env>.json`) and API paths.
/// Every value here is public by design: the mobile client is public + PKCE, no secret.
class AppConstants {
  static const String appName = 'Homeplus Express';

  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:18080/api',
  );

  /// Keycloak is called directly, not through the gateway.
  static const String keycloakUrl = String.fromEnvironment(
    'KEYCLOAK_URL',
    defaultValue: 'http://10.0.2.2:18180',
  );
  static const String shopSlug = String.fromEnvironment(
    'SHOP_SLUG',
    defaultValue: 'homeplus-express',
  );

  // ------------------------------------------------------------------ auth
  static const String clientId = 'erp-shop-app';
  static const String appScheme = 'homeplus-express';
  static const String redirectUri = '$appScheme://callback';
  static const String realmBase =
      '$keycloakUrl/realms/erp-customer/protocol/openid-connect';
  static const String authorizationEndpoint = '$realmBase/auth';
  static const String tokenEndpoint = '$realmBase/token';
  static const String endSessionEndpoint = '$realmBase/logout';
  static const List<String> scopes = ['openid', 'profile'];

  /// TODO(assumption): same versions as terp-web shop-auth ("confirm with PO").
  static const String termsVersion = '2026-11';
  static const String privacyVersion = '2026-11';

  /// Marketing-consent terms version sent with preference changes (AP-04).
  /// TODO(assumption): no separate marketing terms version exists yet; the join form's terms version is used.
  static const String marketingVersion = termsVersion;

  /// App key of the version policy (AP-06), as registered in the back office.
  static const String appId = 'homeplus-express';

  // ------------------------------------------------------------------ paths
  static String _slug() => Uri.encodeComponent(shopSlug);

  /// Public storefront, no auth.
  static String pub(String path) => '/v1/public/shop/${_slug()}$path';

  /// Customer endpoints, bearer token.
  static String shop(String path) => '/v1/shop/${_slug()}$path';

  /// Membership of this shop, bearer token.
  static String me([String path = '']) => '/v1/shop/${_slug()}/me$path';

  static const String publicSettings = '/v1/settings/public';
  static String get home => pub('/home');
  static String get categories => pub('/categories');
  static String get member => me();
  static String get resolveStore => pub('/resolve');

  /// Maintenance and the store's pause (AP-07 / G-07), no token.
  static String get shopStatus => pub('/status');

  /// Shop notices (G-06), no token.
  static String get notices => pub('/notices');
  static String notice(String id) => pub('/notices/${Uri.encodeComponent(id)}');
  static String get shopCategories => pub('/shop-categories');
  static String get popularKeywords => pub('/popular-keywords');
  static String storeItems(String storeId) =>
      pub('/stores/${Uri.encodeComponent(storeId)}/items');
  static String storeItem(String storeId, String itemId) =>
      '${storeItems(storeId)}/${Uri.encodeComponent(itemId)}';
  static String storeSearch(String storeId) =>
      pub('/stores/${Uri.encodeComponent(storeId)}/search');
  static String shopCategoryItems(String storeId, String id) => pub(
    '/stores/${Uri.encodeComponent(storeId)}/shop-categories/'
    '${Uri.encodeComponent(id)}/items',
  );

  /// List page size of every paged call.
  static const int pageSize = 20;

  static String _store(String storeId) =>
      '/stores/${Uri.encodeComponent(storeId)}';

  // Member (C-03 / C-04)
  static String get ageVerification => me('/age-verification');
  static String get addresses => me('/addresses');
  static String address(String id) =>
      me('/addresses/${Uri.encodeComponent(id)}');
  static String addressDefault(String id) => '${address(id)}/default';

  // Cart (C-08)
  static String cart(String storeId) => shop('${_store(storeId)}/cart');
  static String cartItem(String storeId, String itemId) =>
      '${cart(storeId)}/items/${Uri.encodeComponent(itemId)}';
  static String cartBag(String storeId) => '${cart(storeId)}/bag';
  static String plusOne(String storeId) => shop('${_store(storeId)}/plus-one');

  // Orders and payment (C-09 / C-10 / C-11)
  static String placeOrder(String storeId) => shop('${_store(storeId)}/orders');
  static String get orders => shop('/orders');
  static String order(String orderNo) =>
      shop('/orders/${Uri.encodeComponent(orderNo)}');
  static String orderCancel(String orderNo) => '${order(orderNo)}/cancel';
  static String orderPayments(String orderNo) => '${order(orderNo)}/payments';

  /// Sandbox payment (development backends only; 404 in production).
  static String orderSandboxPay(String orderNo) => '${order(orderNo)}/pay';
  static String get mileage => shop('/mileage');

  // Customer inbox (AP-02, notification-service)
  static String get inbox => me('/inbox');
  static String get inboxUnreadCount => me('/inbox/unread-count');
  static String inboxRead(String id) =>
      me('/inbox/${Uri.encodeComponent(id)}/read');
  static String get inboxReadAll => me('/inbox/read-all');

  // Coupon wallet (C-14)
  static String get claimableCoupons => shop('/coupons');
  static String claimCoupon(String couponId) =>
      me('/coupons/${Uri.encodeComponent(couponId)}/claim');
  static String get redeemCoupon => me('/coupons/redeem');
  static String get myCoupons => me('/coupons');

  /// The wallet endpoints refuse pages over 100.
  static const int walletPageSize = 20;
  static const int walletMaxPageSize = 100;

  // Grade (C-14)
  static String get myGrade => shop('/me/grade');

  // After-sale (C-12): returns / exchanges of one delivered order
  static String orderReturns(String orderNo) => '${order(orderNo)}/returns';
  static String orderExchanges(String orderNo) => '${order(orderNo)}/exchanges';
  static String get myReturns => me('/returns');
  static String get myExchanges => me('/exchanges');
  static String returnRequest(String returnNo) =>
      shop('/returns/${Uri.encodeComponent(returnNo)}');
  static String exchangeRequest(String exchangeNo) =>
      shop('/exchanges/${Uri.encodeComponent(exchangeNo)}');
  static String returnCancel(String returnNo) =>
      '${returnRequest(returnNo)}/cancel';
  static String exchangeCancel(String exchangeNo) =>
      '${exchangeRequest(exchangeNo)}/cancel';

  // Reviews (C-13)
  static String get reviews => shop('/reviews');
  static String get myReviews => shop('/reviews/me');
  static String get reviewableItems => me('/reviewable-items');
  static String review(String id) =>
      shop('/reviews/${Uri.encodeComponent(id)}');
  static String itemReviews(String itemId) =>
      shop('/items/${Uri.encodeComponent(itemId)}/reviews');

  /// Item reviews accept pages of at most 50.
  static const int itemReviewsMaxPageSize = 50;

  // Inquiries (C-13)
  static String get inquiries => shop('/inquiries');
  static String inquiry(String id) =>
      shop('/inquiries/${Uri.encodeComponent(id)}');
  static String inquiryPhotos(String id) => '${inquiry(id)}/photos';
  static String inquiryPhoto(String id, String photoId) =>
      '${inquiryPhotos(id)}/${Uri.encodeComponent(photoId)}';
  static String itemQuestions(String itemId) =>
      shop('/items/${Uri.encodeComponent(itemId)}/questions');

  // Customer centre (C-19): the company's public support portal, no token. The slug is the home's `supportSlug`.
  static String support(String slug, [String path = '']) =>
      '/v1/public/support/${Uri.encodeComponent(slug)}$path';
  // App version policy (AP-06): public, no token
  static String appVersionPolicy(String appId) =>
      pub('/app-versions/${Uri.encodeComponent(appId)}');

  // Notification preferences (AP-04)
  static String get preferences => me('/preferences');
  static String get preferencesHistory => me('/preferences/history');

  // My page (P9): wishlist, frequently bought, restock alerts, referral, receipt; privacy history (G-12)
  static String get wishlist => me('/wishlist');
  static String wish(String itemId) =>
      me('/wishlist/${Uri.encodeComponent(itemId)}');
  static String get frequentItems => me('/frequent-items');
  static String get restockAlerts => me('/restock-alerts');
  static String restockAlert(String id) =>
      me('/restock-alerts/${Uri.encodeComponent(id)}');
  static String get referral => me('/referral');
  static String get referralApply => me('/referral/apply');
  static String orderReceipt(String orderNo) => '${order(orderNo)}/receipt';
  static String get privacyHistory => me('/privacy-history');

  /// The my-page lists refuse pages over 100 (the wishlist holds at most 200 by default).
  static const int myPageMaxPageSize = 100;

  /// Longest referral code the backend accepts.
  static const int referralCodeMax = 12;

  static String supportFaqs(String slug) => support(slug, '/faqs');
  static String supportFaqCategories(String slug) =>
      support(slug, '/faq-categories');
  static String supportPage(String slug, String pageSlug) =>
      support(slug, '/pages/${Uri.encodeComponent(pageSlug)}');

  /// App link of an item (share). TODO(assumption): https universal links need the G-10 host.
  static String itemAppLink(String itemId) =>
      'homeplus-express://item/${Uri.encodeComponent(itemId)}';

  // ------------------------------------------------------------------ storage keys
  static const String tokensKey = 'erp.shop.tokens';
  static const String languageKey = 'erp.shop.language';
  static const String storeKey = 'erp.shop.store';
  static const String recentItemsKey = 'erp.shop.recent';
  static const String recentSearchesKey = 'erp.shop.recent-searches';
  static const String dismissedVersionKey = 'erp.shop.dismissed-version';

  // ------------------------------------------------------------------ languages
  static const String defaultLanguage = 'ko';
  static const List<LanguageModel> languages = [
    LanguageModel(code: 'ko', name: '한국어'),
    LanguageModel(code: 'en', name: 'English'),
    LanguageModel(code: 'vi', name: 'Tiếng Việt'),
  ];
  static bool isSupportedLanguage(String? code) =>
      languages.any((l) => l.code == code);
}

class LanguageModel {
  final String code;
  final String name;
  const LanguageModel({required this.code, required this.name});
}
