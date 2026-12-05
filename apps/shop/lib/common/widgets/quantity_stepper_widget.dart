import 'package:get/get.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// − quantity + within [min]..[max]; [onChanged] null disables both buttons.
class QuantityStepperWidget extends StatelessWidget {
  final int quantity;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;

  const QuantityStepperWidget({
    super.key,
    required this.quantity,
    this.min = 1,
    required this.max,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.outlined(
        tooltip: 'qty_decrease'.tr,
        onPressed: onChanged != null && quantity > min
            ? () => onChanged!(quantity - 1)
            : null,
        icon: const Icon(Icons.remove),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 36),
        child: Text(
          '$quantity',
          textAlign: TextAlign.center,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
      ),
      IconButton.outlined(
        tooltip: 'qty_increase'.tr,
        onPressed: onChanged != null && quantity < max
            ? () => onChanged!(quantity + 1)
            : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
