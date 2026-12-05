import 'package:get/get.dart';
import 'package:homeplus_express/features/account/screens/account_screen.dart';
import 'package:homeplus_express/features/cart/screens/cart_screen.dart';
import 'package:homeplus_express/features/category/screens/category_screen.dart';
import 'package:homeplus_express/features/home/screens/home_screen.dart';
import 'package:homeplus_express/features/search/screens/search_screen.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/maintenance_view_widget.dart';
import 'package:homeplus_express/util/material.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  const DashboardScreen({super.key, this.pageIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _index = widget.pageIndex.clamp(0, 4);

  static const _screens = [
    HomeScreen(),
    CategoryScreen(),
    SearchScreen(),
    CartScreen(),
    AccountScreen(),
  ];

  /// Active maintenance (AP-07) replaces the whole shop; it is read at splash, home load and app resume.
  @override
  Widget build(BuildContext context) => GetBuilder<StoreController>(
    builder: (store) => store.underMaintenance
        ? const Scaffold(body: MaintenanceViewWidget())
        : _shop(context),
  );

  Widget _shop(BuildContext context) => PopScope(
    // Back on another tab returns to home first.
    canPop: _index == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _index = 0);
    },
    child: Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: 'tab_home'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.category_outlined),
            selectedIcon: const Icon(Icons.category),
            label: 'tab_categories'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: 'tab_search'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: 'tab_cart'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: 'tab_account'.tr,
          ),
        ],
      ),
    ),
  );
}
