import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/util/material.dart';

/// Placeholder: search is per store (`pub('/stores/{storeId}/search')`) and needs store selection first.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('tab_search'.tr)),
    body: StateMessageWidget(
      icon: Icons.search,
      message: 'search_coming_soon'.tr,
    ),
  );
}
