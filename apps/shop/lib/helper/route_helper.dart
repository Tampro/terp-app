import 'package:get/get.dart';
import 'package:homeplus_express/features/auth/screens/join_screen.dart';
import 'package:homeplus_express/features/auth/screens/login_screen.dart';
import 'package:homeplus_express/features/dashboard/screens/dashboard_screen.dart';
import 'package:homeplus_express/features/splash/screens/splash_screen.dart';

class RouteHelper {
  static const String initial = '/';
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String join = '/join';

  static String getInitialRoute() => initial;

  /// page: 0 home, 1 categories, 2 search, 3 cart, 4 account
  static String getDashboardRoute({int page = 0}) => '$dashboard?page=$page';
  static String getLoginRoute() => login;
  static String getJoinRoute() => join;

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
  ];
}
