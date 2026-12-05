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
  static const String redirectUri = 'homeplus-express://callback';
  static const String realmBase =
      '$keycloakUrl/realms/erp-customer/protocol/openid-connect';
  static const String authorizationEndpoint = '$realmBase/auth';
  static const String tokenEndpoint = '$realmBase/token';
  static const String endSessionEndpoint = '$realmBase/logout';
  static const List<String> scopes = ['openid', 'profile'];

  /// TODO(assumption): same versions as terp-web shop-auth ("confirm with PO").
  static const String termsVersion = '2026-11';
  static const String privacyVersion = '2026-11';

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

  /// App link of an item (share). TODO(assumption): https universal links need the G-10 host.
  static String itemAppLink(String itemId) =>
      'homeplus-express://item/${Uri.encodeComponent(itemId)}';

  // ------------------------------------------------------------------ storage keys
  static const String tokensKey = 'erp.shop.tokens';
  static const String languageKey = 'erp.shop.language';
  static const String storeKey = 'erp.shop.store';
  static const String recentItemsKey = 'erp.shop.recent';
  static const String recentSearchesKey = 'erp.shop.recent-searches';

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
