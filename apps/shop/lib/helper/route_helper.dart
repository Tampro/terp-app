import 'package:get/get.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/screens/aftersale_detail_screen.dart';
import 'package:homeplus_express/features/aftersale/screens/aftersale_request_screen.dart';
import 'package:homeplus_express/features/aftersale/screens/aftersale_screen.dart';
import 'package:homeplus_express/features/aftersale/screens/my_aftersale_screen.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/screens/inquiry_ask_screen.dart';
import 'package:homeplus_express/features/inquiry/screens/inquiry_detail_screen.dart';
import 'package:homeplus_express/features/inquiry/screens/inquiry_list_screen.dart';
import 'package:homeplus_express/features/inquiry/screens/item_questions_screen.dart';
import 'package:homeplus_express/features/loyalty/screens/mileage_screen.dart';
import 'package:homeplus_express/features/review/screens/item_reviews_screen.dart';
import 'package:homeplus_express/features/review/screens/my_reviews_screen.dart';
import 'package:homeplus_express/features/review/screens/review_write_screen.dart';
import 'package:homeplus_express/features/inbox/screens/inbox_screen.dart';
import 'package:homeplus_express/features/notice/screens/notice_detail_screen.dart';
import 'package:homeplus_express/features/notice/screens/notice_list_screen.dart';
import 'package:homeplus_express/features/support/screens/support_page_screen.dart';
import 'package:homeplus_express/features/support/screens/support_screen.dart';
import 'package:homeplus_express/features/address/screens/address_form_screen.dart';
import 'package:homeplus_express/features/address/screens/address_screen.dart';
import 'package:homeplus_express/features/checkout/screens/checkout_screen.dart';
import 'package:homeplus_express/features/coupon/screens/coupon_claim_screen.dart';
import 'package:homeplus_express/features/coupon/screens/my_coupons_screen.dart';
import 'package:homeplus_express/features/order/screens/order_detail_screen.dart';
import 'package:homeplus_express/features/order/screens/order_list_screen.dart';
import 'package:homeplus_express/features/auth/screens/join_screen.dart';
import 'package:homeplus_express/features/auth/screens/login_screen.dart';
import 'package:homeplus_express/features/dashboard/screens/dashboard_screen.dart';
import 'package:homeplus_express/features/item/screens/category_items_screen.dart';
import 'package:homeplus_express/features/item/screens/collection_screen.dart';
import 'package:homeplus_express/features/item/screens/item_detail_screen.dart';
import 'package:homeplus_express/features/splash/screens/splash_screen.dart';
import 'package:homeplus_express/features/app_version/screens/update_required_screen.dart';
import 'package:homeplus_express/features/preferences/screens/consent_history_screen.dart';
import 'package:homeplus_express/features/preferences/screens/notification_settings_screen.dart';
import 'package:homeplus_express/features/store/screens/store_screen.dart';
import 'package:homeplus_express/features/mypage/screens/frequent_items_screen.dart';
import 'package:homeplus_express/features/mypage/screens/privacy_history_screen.dart';
import 'package:homeplus_express/features/mypage/screens/receipt_screen.dart';
import 'package:homeplus_express/features/mypage/screens/referral_screen.dart';
import 'package:homeplus_express/features/mypage/screens/restock_alerts_screen.dart';
import 'package:homeplus_express/features/mypage/screens/wishlist_screen.dart';
import 'package:homeplus_express/util/material.dart';

class RouteHelper {
  static const String initial = '/';
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String join = '/join';
  static const String store = '/store';
  static const String categoryItems = '/category';
  static const String collection = '/collection';
  static const String item = '/item';
  static const String addresses = '/addresses';
  static const String addressForm = '/address-form';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String orderDetail = '/order';
  static const String coupons = '/coupons';
  static const String couponClaim = '/coupons/claim';
  static const String mileage = '/mileage';
  static const String aftersale = '/aftersale';
  static const String aftersaleRequest = '/aftersale/request';
  static const String myAftersale = '/aftersale/mine';
  static const String aftersaleDetail = '/aftersale/detail';
  static const String myReviews = '/reviews';
  static const String reviewWrite = '/reviews/write';
  static const String itemReviews = '/item/reviews';
  static const String inquiries = '/inquiries';
  static const String inquiryAsk = '/inquiries/ask';
  static const String inquiryDetail = '/inquiry';
  static const String itemQuestions = '/item/questions';
  static const String support = '/support';
  static const String supportPage = '/support/page';
  static const String inbox = '/inbox';
  static const String notices = '/notices';
  static const String noticeDetail = '/notice';
  static const String updateRequired = '/update-required';
  static const String notificationSettings = '/settings/notifications';
  static const String consentHistory = '/settings/notifications/history';
  static const String wishlist = '/wishlist';
  static const String frequentItems = '/frequent-items';
  static const String restockAlerts = '/restock-alerts';
  static const String referral = '/referral';
  static const String privacyHistory = '/privacy-history';
  static const String receipt = '/order/receipt';

  static String getInitialRoute() => initial;

  /// page: 0 home, 1 categories, 2 search, 3 cart, 4 account
  static String getDashboardRoute({int page = 0}) => '$dashboard?page=$page';
  static String getLoginRoute() => login;
  static String getJoinRoute() => join;
  static String getStoreRoute() => store;
  static String getCategoryItemsRoute(String id, {String? name}) =>
      '$categoryItems?${_query({'id': id, 'name': name})}';
  static String getCollectionRoute(String id, {String? name}) =>
      '$collection?${_query({'id': id, 'name': name})}';
  static String getItemRoute(String id) => '$item?${_query({'id': id})}';
  static String getAddressesRoute() => addresses;

  /// [id] null = add a new address.
  static String getAddressFormRoute({String? id}) =>
      id == null ? addressForm : '$addressForm?${_query({'id': id})}';
  static String getCheckoutRoute() => checkout;
  static String getOrdersRoute() => orders;
  static String getOrderDetailRoute(String orderNo) =>
      '$orderDetail?${_query({'no': orderNo})}';
  static String getCouponsRoute() => coupons;
  static String getCouponClaimRoute() => couponClaim;
  static String getMileageRoute() => mileage;
  static String getAftersaleRoute(String orderNo) =>
      '$aftersale?${_query({'no': orderNo})}';
  static String getAftersaleRequestRoute(String orderNo, AftersaleKind kind) =>
      '$aftersaleRequest?${_query({'no': orderNo, 'kind': kind.param})}';
  static String getMyAftersaleRoute() => myAftersale;
  static String getAftersaleDetailRoute(AftersaleKind kind, String number) =>
      '$aftersaleDetail?${_query({'kind': kind.param, 'no': number})}';
  static String getMyReviewsRoute() => myReviews;

  /// Write ([orderNo] + [itemId]) or edit ([id] + current [rating] / [content]).
  static String getReviewWriteRoute({
    String? id,
    String? orderNo,
    String? itemId,
    String? itemName,
    int? rating,
    String? content,
  }) =>
      '$reviewWrite?${_query({'id': id, 'no': orderNo, 'item': itemId, 'name': itemName, 'rating': rating?.toString(), 'content': content})}';
  static String getItemReviewsRoute(String itemId) =>
      '$itemReviews?${_query({'id': itemId})}';
  static String getInquiriesRoute() => inquiries;

  /// 1:1 by default (optionally about [orderNo]); [InquiryKind.product] needs [storeId] + [itemId].
  static String getInquiryAskRoute({
    InquiryKind kind = InquiryKind.oneToOne,
    String? orderNo,
    String? storeId,
    String? itemId,
    String? itemName,
  }) =>
      '$inquiryAsk?${_query({'kind': kind.apiValue, 'no': orderNo, 'store': storeId, 'item': itemId, 'name': itemName})}';
  static String getInquiryDetailRoute(String id) =>
      '$inquiryDetail?${_query({'id': id})}';
  static String getItemQuestionsRoute(
    String itemId, {
    String? storeId,
    String? itemName,
  }) =>
      '$itemQuestions?${_query({'id': itemId, 'store': storeId, 'name': itemName})}';
  static String getSupportRoute() => support;
  static String getInboxRoute() => inbox;
  static String getNoticesRoute() => notices;
  static String getNoticeDetailRoute(String id) =>
      '$noticeDetail?${_query({'id': id})}';
  static String getUpdateRequiredRoute() => updateRequired;
  static String getNotificationSettingsRoute() => notificationSettings;
  static String getConsentHistoryRoute() => consentHistory;
  static String getWishlistRoute() => wishlist;
  static String getFrequentItemsRoute() => frequentItems;
  static String getRestockAlertsRoute() => restockAlerts;
  static String getReferralRoute() => referral;
  static String getPrivacyHistoryRoute() => privacyHistory;
  static String getReceiptRoute(String orderNo) =>
      '$receipt?${_query({'no': orderNo})}';
  static String getSupportPageRoute(
    String slug,
    String pageSlug, {
    String? title,
  }) =>
      '$supportPage?${_query({'slug': slug, 'page': pageSlug, 'title': title})}';

  static String _query(Map<String, String?> params) => Uri(
    queryParameters: {
      for (final e in params.entries)
        if (e.value != null) e.key: e.value!,
    },
  ).query;

  static final List<GetPage> routes = [
    GetPage(name: initial, page: () => const SplashScreen()),
    GetPage(
      name: dashboard,
      page: () => DashboardScreen(
        pageIndex: int.tryParse(Get.parameters['page'] ?? '') ?? 0,
      ),
    ),
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: join, page: () => const JoinScreen()),
    GetPage(name: store, page: () => const StoreScreen()),
    GetPage(
      name: categoryItems,
      page: () => CategoryItemsScreen(
        categoryId: Get.parameters['id'] ?? '',
        name: Get.parameters['name'],
      ),
    ),
    GetPage(
      name: collection,
      page: () => CollectionScreen(
        shopCategoryId: Get.parameters['id'] ?? '',
        name: Get.parameters['name'],
      ),
    ),
    // Distinct keys so item → item (recently viewed) builds a new screen.
    GetPage(
      name: item,
      page: () => ItemDetailScreen(
        key: ValueKey(Get.parameters['id']),
        itemId: Get.parameters['id'] ?? '',
      ),
    ),
    GetPage(name: addresses, page: () => const AddressScreen()),
    GetPage(
      name: addressForm,
      page: () => AddressFormScreen(addressId: Get.parameters['id']),
    ),
    GetPage(name: checkout, page: () => const CheckoutScreen()),
    GetPage(name: orders, page: () => const OrderListScreen()),
    GetPage(
      name: orderDetail,
      page: () => OrderDetailScreen(
        key: ValueKey(Get.parameters['no']),
        orderNo: Get.parameters['no'] ?? '',
      ),
    ),
    GetPage(name: coupons, page: () => const MyCouponsScreen()),
    GetPage(name: couponClaim, page: () => const CouponClaimScreen()),
    GetPage(name: mileage, page: () => const MileageScreen()),
    GetPage(
      name: aftersale,
      page: () => AftersaleScreen(
        key: ValueKey(Get.parameters['no']),
        orderNo: Get.parameters['no'] ?? '',
      ),
    ),
    GetPage(
      name: aftersaleRequest,
      page: () => AftersaleRequestScreen(
        orderNo: Get.parameters['no'] ?? '',
        kind: AftersaleKind.fromParam(Get.parameters['kind']),
      ),
    ),
    GetPage(name: myAftersale, page: () => const MyAftersaleScreen()),
    GetPage(
      name: aftersaleDetail,
      page: () => AftersaleDetailScreen(
        key: ValueKey('${Get.parameters['kind']}/${Get.parameters['no']}'),
        kind: AftersaleKind.fromParam(Get.parameters['kind']),
        number: Get.parameters['no'] ?? '',
      ),
    ),
    GetPage(name: myReviews, page: () => const MyReviewsScreen()),
    GetPage(
      name: reviewWrite,
      page: () => ReviewWriteScreen(
        id: Get.parameters['id'],
        orderNo: Get.parameters['no'],
        itemId: Get.parameters['item'],
        itemName: Get.parameters['name'],
        rating: int.tryParse(Get.parameters['rating'] ?? '') ?? 0,
        content: Get.parameters['content'] ?? '',
      ),
    ),
    GetPage(
      name: itemReviews,
      page: () => ItemReviewsScreen(itemId: Get.parameters['id'] ?? ''),
    ),
    GetPage(name: inquiries, page: () => const InquiryListScreen()),
    GetPage(
      name: inquiryAsk,
      page: () => InquiryAskScreen(
        kind:
            InquiryKind.fromApi(Get.parameters['kind']) ?? InquiryKind.oneToOne,
        orderNo: Get.parameters['no'],
        storeId: Get.parameters['store'],
        itemId: Get.parameters['item'],
        itemName: Get.parameters['name'],
      ),
    ),
    GetPage(
      name: inquiryDetail,
      page: () => InquiryDetailScreen(
        key: ValueKey(Get.parameters['id']),
        inquiryId: Get.parameters['id'] ?? '',
      ),
    ),
    GetPage(
      name: itemQuestions,
      page: () => ItemQuestionsScreen(
        itemId: Get.parameters['id'] ?? '',
        storeId: Get.parameters['store'],
        itemName: Get.parameters['name'],
      ),
    ),
    GetPage(name: support, page: () => const SupportScreen()),
    GetPage(name: inbox, page: () => const InboxScreen()),
    GetPage(name: notices, page: () => const NoticeListScreen()),
    GetPage(
      name: noticeDetail,
      page: () => NoticeDetailScreen(
        key: ValueKey(Get.parameters['id']),
        noticeId: Get.parameters['id'] ?? '',
      ),
    ),
    GetPage(name: updateRequired, page: () => const UpdateRequiredScreen()),
    GetPage(
      name: notificationSettings,
      page: () => const NotificationSettingsScreen(),
    ),
    GetPage(name: consentHistory, page: () => const ConsentHistoryScreen()),
    GetPage(name: wishlist, page: () => const WishlistScreen()),
    GetPage(name: frequentItems, page: () => const FrequentItemsScreen()),
    GetPage(name: restockAlerts, page: () => const RestockAlertsScreen()),
    GetPage(name: referral, page: () => const ReferralScreen()),
    GetPage(name: privacyHistory, page: () => const PrivacyHistoryScreen()),
    GetPage(
      name: receipt,
      page: () => ReceiptScreen(
        key: ValueKey(Get.parameters['no']),
        orderNo: Get.parameters['no'] ?? '',
      ),
    ),
    GetPage(
      name: supportPage,
      page: () => SupportPageScreen(
        slug: Get.parameters['slug'] ?? '',
        pageSlug: Get.parameters['page'] ?? '',
        title: Get.parameters['title'],
      ),
    ),
  ];
}
