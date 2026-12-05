import 'package:get/get.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Label, recipient, address and the serving store of one address; [trailing] / [actions] by screen.
class AddressCardWidget extends StatelessWidget {
  final AddressModel address;
  final bool selected;
  final VoidCallback? onTap;
  final List<Widget> actions;

  const AddressCardWidget({
    super.key,
    required this.address,
    this.selected = false,
    this.onTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = address;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (onTap != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: Dimensions.paddingSizeSmall,
                      ),
                      child: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selected ? scheme.primary : null,
                      ),
                    ),
                  Expanded(child: Text(a.label ?? '-', style: robotoBold)),
                  if (a.isDefault)
                    Text(
                      'addr_default'.tr,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text(
                [
                  a.recipientName,
                  a.phone,
                ].where((s) => s != null && s.isNotEmpty).join(' · '),
              ),
              Text(
                '[${a.postcode ?? ''}] ${a.fullAddress}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text(
                a.servingStore != null
                    ? 'addr_served_by'.trParams({
                        'store': a.servingStore!.name ?? '',
                      })
                    : 'addr_not_served'.tr,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall,
                  color: a.servingStore != null ? scheme.primary : scheme.error,
                ),
              ),
              if (actions.isNotEmpty)
                Wrap(spacing: Dimensions.paddingSizeSmall, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
