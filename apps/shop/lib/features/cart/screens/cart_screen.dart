import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/util/material.dart';

/// Placeholder: the cart is per store (`shop('/stores/{storeId}/cart')`) and needs store selection first.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('tab_cart'.tr)),
    body: StateMessageWidget(
      icon: Icons.shopping_cart_outlined,
      message: 'cart_coming_soon'.tr,
    ),
  );
}
