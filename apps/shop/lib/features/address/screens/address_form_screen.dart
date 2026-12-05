import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/features/address/controllers/address_controller.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Add / edit a delivery address. The backend needs the position (lat / lon) to find the serving store. There is no
/// address search (JUSO) in this app yet: the fields are typed by hand and the position comes from "use my current
/// location", as in the old app.
class AddressFormScreen extends StatelessWidget {
  final String? addressId;
  const AddressFormScreen({super.key, this.addressId});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(addressId == null ? 'addr_add'.tr : 'addr_edit'.tr),
    ),
    body: MemberGateWidget(
      builder: (_) {
        final existing = Get.find<AddressController>().byId(addressId);
        return _AddressForm(
          id: addressId,
          initial: existing == null
              ? AddressDraft()
              : AddressDraft.of(existing),
        );
      },
    ),
  );
}

class _AddressForm extends StatefulWidget {
  final String? id;
  final AddressDraft initial;
  const _AddressForm({this.id, required this.initial});

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  late final AddressDraft _d = widget.initial;
  late final bool _wasDefault = widget.initial.isDefault;
  bool _shown = false;
  String? _locationProblem;

  String? _err(Map<AddressField, String> problems, AddressField f) =>
      _shown && problems[f] != null ? problems[f]!.tr : null;

  Widget _field(
    Map<AddressField, String> problems,
    AddressField f,
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int? maxLength,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
    child: TextFormField(
      initialValue: value,
      onChanged: (v) => setState(() => onChanged(v)),
      maxLength: maxLength,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        errorText: _err(problems, f),
        counterText: '',
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Future<void> _save(AddressController c) async {
    setState(() => _shown = true);
    if (await c.save(widget.id, _d) && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AddressController>(
    builder: (c) {
      final problems = c.validate(_d);
      final scheme = Theme.of(context).colorScheme;
      final positionError =
          _locationProblem?.tr ?? _err(problems, AddressField.position);
      return ListView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        children: [
          _field(
            problems,
            AddressField.label,
            'addr_label'.tr,
            _d.label,
            (v) => _d.label = v,
            maxLength: 30,
          ),
          _field(
            problems,
            AddressField.recipientName,
            'addr_recipient'.tr,
            _d.recipientName,
            (v) => _d.recipientName = v,
            maxLength: 50,
          ),
          _field(
            problems,
            AddressField.phone,
            'addr_phone'.tr,
            _d.phone,
            (v) => _d.phone = v,
            maxLength: 20,
            keyboard: TextInputType.phone,
          ),
          _field(
            problems,
            AddressField.postcode,
            'addr_postcode'.tr,
            _d.postcode,
            (v) => _d.postcode = v,
            maxLength: 5,
            keyboard: TextInputType.number,
          ),
          _field(
            problems,
            AddressField.address1,
            'addr_address1'.tr,
            _d.address1,
            (v) => _d.address1 = v,
            maxLength: 200,
          ),
          _field(
            problems,
            AddressField.address2,
            'addr_address2'.tr,
            _d.address2,
            (v) => _d.address2 = v,
            maxLength: 200,
          ),
          _field(
            problems,
            AddressField.deliveryNote,
            'addr_note'.tr,
            _d.deliveryNote,
            (v) => _d.deliveryNote = v,
            maxLength: 200,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('addr_position'.tr, style: robotoMedium),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(
                    _d.lat != null && _d.lon != null
                        ? '${_d.lat!.toStringAsFixed(5)}, ${_d.lon!.toStringAsFixed(5)}'
                        : 'addr_no_position_yet'.tr,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  OutlinedButton.icon(
                    onPressed: c.isLocating
                        ? null
                        : () async {
                            final problem = await c.locate(_d);
                            if (mounted) {
                              setState(() => _locationProblem = problem);
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(
                        Dimensions.touchTarget,
                      ),
                    ),
                    icon: const Icon(Icons.my_location),
                    label: Text('addr_use_location'.tr),
                  ),
                  if (positionError != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeExtraSmall,
                      ),
                      child: Text(
                        positionError,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(
                    'addr_no_search_note'.tr,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeSmall,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_wasDefault)
            SwitchListTile(
              title: Text('addr_set_default'.tr),
              value: _d.isDefault,
              onChanged: (v) => setState(() => _d.isDefault = v),
            ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          CustomButtonWidget(
            buttonText: 'common_save'.tr,
            isLoading: c.isSaving,
            onPressed: () => _save(c),
          ),
        ],
      );
    },
  );
}
