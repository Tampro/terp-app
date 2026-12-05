import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/address/widgets/address_card_widget.dart';
import 'package:homeplus_express/features/cart/widgets/cart_totals_widget.dart';
import 'package:homeplus_express/features/checkout/controllers/checkout_controller.dart';
import 'package:homeplus_express/features/checkout/widgets/coupon_picker_widget.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/services/order_service.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-09 checkout of the selected store's cart.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CheckoutController _controller = Get.find();
  final TextEditingController _note = TextEditingController();
  final TextEditingController _points = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.start();
  }

  @override
  void dispose() {
    _note.dispose();
    _points.dispose();
    super.dispose();
  }

  Future<void> _pickCoupon(CheckoutController c) async {
    final id = await Get.bottomSheet<String>(
      CouponPickerWidget(
        coupons: c.cart?.coupons ?? const [],
        selectedId: c.walletCouponId,
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
    );
    if (id == null) return;
    await c.selectCoupon(id.isEmpty ? null : id);
  }

  Future<void> _addAddress(AddressController a) async {
    await Get.toNamed(RouteHelper.getAddressFormRoute());
    await a.getAddresses();
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Dimensions.paddingSizeSmall,
      Dimensions.paddingSizeDefault,
      Dimensions.paddingSizeSmall,
      Dimensions.paddingSizeExtraSmall,
    ),
    child: Text(title, style: robotoBold),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('co_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<AddressController>(
        builder: (addresses) => GetBuilder<CheckoutController>(
          builder: (c) => _body(context, c, addresses),
        ),
      ),
    ),
  );

  Widget _body(
    BuildContext context,
    CheckoutController c,
    AddressController a,
  ) {
    final cart = c.cart;
    if (cart == null && (c.isLoading || a.addresses == null && a.isLoading)) {
      return const CustomShimmerListWidget();
    }
    if (cart == null) {
      return StateMessageWidget(
        icon: Icons.cloud_off_outlined,
        message: c.error?.isNetworkError == true
            ? 'common_offline'.tr
            : (c.error?.message ?? 'common_error'.tr),
        onRetry: c.preview,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final list = a.addresses ?? const [];
    final selectedAddress = c.addressId;
    final coupon = c.selectedCoupon;
    final pointsPreview = OrderService.normalizePoints(_points.text, c.balance);
    return ListView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      children: [
        _section('co_address'.tr),
        if (list.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('co_no_address'.tr),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  CustomButtonWidget(
                    buttonText: 'addr_add'.tr,
                    outlined: true,
                    onPressed: () => _addAddress(a),
                  ),
                ],
              ),
            ),
          )
        else
          for (final address in list)
            AddressCardWidget(
              address: address,
              selected: address.id == selectedAddress,
              onTap: () => c.selectAddress(address.id),
            ),
        _section('co_substitution'.tr),
        SegmentedButton<Substitution>(
          segments: [
            ButtonSegment(
              value: Substitution.allow,
              label: Text('co_sub_allow'.tr),
            ),
            ButtonSegment(
              value: Substitution.deny,
              label: Text('co_sub_deny'.tr),
            ),
          ],
          selected: {c.substitution},
          onSelectionChanged: (s) => c.setSubstitution(s.first),
        ),
        _section('co_note'.tr),
        TextField(
          controller: _note,
          maxLength: OrderService.noteMax,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'co_note_hint'.tr,
            border: const OutlineInputBorder(),
          ),
        ),
        _section('cart_coupon'.tr),
        Card(
          child: ListTile(
            leading: const Icon(Icons.local_offer_outlined),
            title: Text(coupon?.name ?? 'co_coupon_select'.tr),
            subtitle: Text(
              CheckoutController.codeText(cart.couponError) ??
                  'co_coupon_available'.trParams({
                    'n': '${cart.coupons.where((x) => x.applies).length}',
                  }),
              style: TextStyle(
                color: cart.couponError != null ? scheme.error : null,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickCoupon(c),
          ),
        ),
        _section('co_use_points'.trParams({'n': '${c.balance}'})),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _points,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  helperText: 'co_points_rule'.tr,
                  suffixText: pointsPreview > 0 ? '→ $pointsPreview' : null,
                  errorText: CheckoutController.codeText(cart.pointsError),
                  errorMaxLines: 2,
                ),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            SizedBox(
              height: Dimensions.touchTarget + 8,
              child: OutlinedButton(
                onPressed: c.isLoading
                    ? null
                    : () async {
                        final applied = await c.applyPoints(_points.text);
                        _points.text = applied > 0 ? '$applied' : '';
                      },
                child: Text('co_apply'.tr),
              ),
            ),
          ],
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        CartTotalsWidget(data: TotalsData.ofCart(cart)),
        if (c.pendingOrderNo != null)
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CustomButtonWidget(
              buttonText: 'co_open_pending'.tr,
              outlined: true,
              onPressed: () => Get.offNamed(
                RouteHelper.getOrderDetailRoute(c.pendingOrderNo!),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: CustomButtonWidget(
            buttonText: 'co_place'.trParams({
              'amount': PriceConverterHelper.convertPrice(cart.total),
            }),
            isLoading: c.isPlacing,
            onPressed:
                selectedAddress != null && cart.canCheckout && !c.isLoading
                ? () => c.place(_note.text)
                : null,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),
      ],
    );
  }
}
