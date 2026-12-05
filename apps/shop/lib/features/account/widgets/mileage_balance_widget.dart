import 'package:get/get.dart';
import 'package:homeplus_express/features/order/domain/services/order_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Points balance (GET shop('/mileage')); hidden when it cannot be read. Tap: the points history.
class MileageBalanceWidget extends StatefulWidget {
  const MileageBalanceWidget({super.key});

  @override
  State<MileageBalanceWidget> createState() => _MileageBalanceWidgetState();
}

class _MileageBalanceWidgetState extends State<MileageBalanceWidget> {
  int? _balance;
  int _expiring = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await Get.find<OrderServiceInterface>().getMileage();
    if (!mounted || !result.isSuccess) return;
    setState(() {
      _balance = result.data?.balance ?? 0;
      _expiring = result.data?.expiringSoon ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final balance = _balance;
    if (balance == null) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: const Icon(Icons.savings_outlined),
        onTap: () => Get.toNamed(RouteHelper.getMileageRoute()),
        title: Text('mil_title'.tr),
        subtitle: _expiring > 0
            ? Text('mil_expiring'.trParams({'n': '$_expiring'}))
            : null,
        trailing: Text(
          'mil_balance'.trParams({'n': '$balance'}),
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
      ),
    );
  }
}
