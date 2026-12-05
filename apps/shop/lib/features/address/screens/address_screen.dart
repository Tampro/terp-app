import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/address/domain/services/address_service.dart';
import 'package:homeplus_express/features/address/widgets/address_card_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-04 my delivery addresses: make default, edit, delete, add up to 10 (MEM_008).
class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<AddressController>().getAddresses();
  }

  Future<void> _delete(AddressController c, AddressModel a) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('common_delete'.tr),
        content: Text('addr_delete_confirm'.trParams({'label': a.label ?? ''})),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_delete'.tr),
          ),
        ],
      ),
    );
    if (ok == true) await c.delete(a);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('addr_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<AddressController>(
        builder: (c) {
          final list = c.addresses;
          if (list == null && c.isLoading) {
            return const CustomShimmerListWidget();
          }
          if (list == null && c.error != null) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: c.error!.isNetworkError
                  ? 'common_offline'.tr
                  : (c.error!.message ?? 'common_error'.tr),
              onRetry: c.getAddresses,
            );
          }
          final rows = list ?? const <AddressModel>[];
          final full = rows.length >= AddressService.maxAddresses;
          return RefreshIndicator(
            onRefresh: c.getAddresses,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              children: [
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                    child: Text('addr_empty'.tr, textAlign: TextAlign.center),
                  ),
                for (final a in rows)
                  AddressCardWidget(
                    address: a,
                    actions: [
                      if (!a.isDefault)
                        TextButton(
                          onPressed: () => c.makeDefault(a),
                          child: Text('addr_make_default'.tr),
                        ),
                      TextButton(
                        onPressed: a.id == null
                            ? null
                            : () => Get.toNamed(
                                RouteHelper.getAddressFormRoute(id: a.id),
                              ),
                        child: Text('common_edit'.tr),
                      ),
                      TextButton(
                        onPressed: () => _delete(c, a),
                        child: Text('common_delete'.tr),
                      ),
                    ],
                  ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                if (full)
                  Text(
                    'addr_full'.trParams({
                      'n': '${AddressService.maxAddresses}',
                    }),
                    textAlign: TextAlign.center,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomButtonWidget(
                      buttonText: 'addr_add'.tr,
                      icon: Icons.add_location_alt_outlined,
                      onPressed: () =>
                          Get.toNamed(RouteHelper.getAddressFormRoute()),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
