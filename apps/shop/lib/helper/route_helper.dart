import 'package:get/get.dart';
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
import 'package:homeplus_express/features/store/screens/store_screen.dart';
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
  ];
}
