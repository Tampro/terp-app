import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/quantity_stepper_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/aftersale/controllers/aftersale_controller.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/domain/services/aftersale_service.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-12 request a return or an exchange: pick lines and quantities, a reason (an exchange refuses CHANGE_OF_MIND), an
/// optional note. The backend checks the window and what is left (RET_xxx / EXC_xxx, shown with its message).
class AftersaleRequestScreen extends StatefulWidget {
  final String orderNo;
  final AftersaleKind kind;
  const AftersaleRequestScreen({
    super.key,
    required this.orderNo,
    required this.kind,
  });

  @override
  State<AftersaleRequestScreen> createState() => _AftersaleRequestScreenState();
}

class _AftersaleRequestScreenState extends State<AftersaleRequestScreen> {
  final AftersaleController _controller = Get.find();
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.startRequest(widget.orderNo, widget.kind);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await _controller.submit(
      widget.kind,
      widget.orderNo,
      _note.text,
    );
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.kind.titleKey.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<AftersaleController>(
        builder: (c) {
          final o = c.order;
          if (o == null && c.orderError == null) {
            return const CustomShimmerListWidget();
          }
          if (o == null) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: c.orderError!.isNetworkError
                  ? 'common_offline'.tr
                  : (c.orderError!.message ?? 'common_error'.tr),
              onRetry: () => c.startRequest(widget.orderNo, widget.kind),
            );
          }
          final muted = TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          );
          return ListView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            children: [
              Text(
                widget.kind == AftersaleKind.exchange
                    ? 'as_exchange_note'.tr
                    : 'as_fee_note'.tr,
                style: muted,
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('as_pick_items'.tr, style: robotoBold),
              for (final l in o.lines)
                if (l.itemId != null && AftersaleService.returnable(l) > 0)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.name ?? '-'),
                    subtitle: Text('× ${AftersaleService.returnable(l)}'),
                    trailing: QuantityStepperWidget(
                      quantity: c.picked[l.itemId] ?? 0,
                      min: 0,
                      max: AftersaleService.returnable(l),
                      onChanged: (q) => c.setQuantity(l, q),
                    ),
                  ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('as_reason'.tr, style: robotoBold),
              RadioGroup<AftersaleReason>(
                groupValue: c.reason,
                onChanged: c.setReason,
                child: Column(
                  children: [
                    for (final r in AftersaleReason.allowedFor(widget.kind))
                      RadioListTile<AftersaleReason>(
                        contentPadding: EdgeInsets.zero,
                        value: r,
                        title: Text(r.labelKey.tr),
                      ),
                  ],
                ),
              ),
              TextField(
                controller: _note,
                maxLength: AftersaleService.noteMax,
                maxLines: 4,
                minLines: 2,
                decoration: InputDecoration(
                  labelText: 'as_note'.tr,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              CustomButtonWidget(
                buttonText: 'as_submit'.tr,
                isLoading: c.isSubmitting,
                onPressed: _submit,
              ),
            ],
          );
        },
      ),
    ),
  );
}
