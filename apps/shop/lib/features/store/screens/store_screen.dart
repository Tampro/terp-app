import 'package:get/get.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/address/widgets/address_card_widget.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-04 choose the delivering store: the phone's location once → `/resolve`, or a saved address (members) → the store
/// serving it. There is no store list endpoint.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('store_choose'.tr)),
    body: GetBuilder<StoreController>(
      builder: (controller) {
        final scheme = Theme.of(context).colorScheme;
        final current = controller.selectedStore;
        return ListView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          children: [
            if (current != null)
              ListTile(
                leading: const Icon(Icons.storefront),
                title: Text(
                  'store_current'.trParams({'name': current.displayName}),
                  style: robotoMedium,
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'store_location_why'.tr,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    FilledButton.icon(
                      onPressed: controller.isResolving
                          ? null
                          : () async {
                              final ok = await controller.useLocation();
                              if (ok && context.mounted) Get.back();
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          Dimensions.touchTarget,
                        ),
                      ),
                      icon: controller.isResolving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text('store_use_location'.tr),
                    ),
                  ],
                ),
              ),
            ),
            if (controller.errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Text(
                  controller.errorMessage!,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            const _SavedAddresses(),
          ],
        );
      },
    ),
  );
}

/// Members: their saved addresses; tapping one shops from the store that serves it.
class _SavedAddresses extends StatelessWidget {
  const _SavedAddresses();

  @override
  Widget build(BuildContext context) => GetBuilder<AuthController>(
    builder: (auth) {
      if (!auth.isMember) return const SizedBox.shrink();
      return GetBuilder<AddressController>(
        initState: (_) => Get.find<AddressController>().getAddresses(),
        builder: (c) {
          final list = c.addresses ?? const [];
          final selectedId = Get.find<StoreController>().storeId;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('store_addresses'.tr, style: robotoBold),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              if (c.isLoading && c.addresses == null)
                const Center(child: CircularProgressIndicator()),
              for (final a in list)
                AddressCardWidget(
                  address: a,
                  selected:
                      a.servingStore?.id != null &&
                      a.servingStore?.id == selectedId,
                  onTap: () async {
                    if (await c.chooseForShopping(a) && context.mounted) {
                      Get.back();
                    }
                  },
                ),
              TextButton.icon(
                onPressed: () async {
                  await Get.toNamed(RouteHelper.getAddressFormRoute());
                  await c.getAddresses();
                },
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text('addr_add'.tr),
              ),
            ],
          );
        },
      );
    },
  );
}
