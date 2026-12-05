import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_app_bar_widget.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-02 join the shop: terms + privacy required (MEM_005), marketing optional.
class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  bool _terms = false;
  bool _privacy = false;
  bool _marketing = false;

  void _leave() => Get.offAllNamed(RouteHelper.getDashboardRoute());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBarWidget(title: 'join_title'.tr),
    body: SafeArea(
      child: GetBuilder<AuthController>(
        builder: (auth) => ListView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          children: [
            CheckboxListTile(
              value: _terms,
              onChanged: (v) => setState(() => _terms = v ?? false),
              title: Text('join_terms'.tr),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _privacy,
              onChanged: (v) => setState(() => _privacy = v ?? false),
              title: Text('join_privacy'.tr),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _marketing,
              onChanged: (v) => setState(() => _marketing = v ?? false),
              title: Text('join_marketing'.tr),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            CustomButtonWidget(
              buttonText: 'join_submit'.tr,
              isLoading: auth.isLoading,
              onPressed: _terms && _privacy
                  ? () async {
                      final joined = await auth.join(
                        marketingAgreed: _marketing,
                      );
                      if (joined) _leave();
                    }
                  : null,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            CustomButtonWidget(
              buttonText: 'join_later'.tr,
              outlined: true,
              onPressed: _leave,
            ),
          ],
        ),
      ),
    ),
  );
}
