import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/features/support/domain/services/support_service_interface.dart';
import 'package:homeplus_express/helper/html_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-19 one page of the support portal (terms, guides), its HTML shown as plain text.
class SupportPageScreen extends StatefulWidget {
  final String slug;
  final String pageSlug;
  final String? title;
  const SupportPageScreen({
    super.key,
    required this.slug,
    required this.pageSlug,
    this.title,
  });

  @override
  State<SupportPageScreen> createState() => _SupportPageScreenState();
}

class _SupportPageScreenState extends State<SupportPageScreen> {
  final SupportServiceInterface _service = Get.find();
  ApiResult<SupportPageModel>? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _result = null);
    final r = await _service.getPage(widget.slug, widget.pageSlug);
    if (mounted) setState(() => _result = r);
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final Widget body;
    if (r == null) {
      body = const CustomLoaderWidget();
    } else if (!r.isSuccess) {
      body = StateMessageWidget(
        icon: Icons.cloud_off_outlined,
        message: r.isNetworkError
            ? 'common_offline'.tr
            : (r.message ?? 'common_error'.tr),
        onRetry: _load,
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        children: [SelectableText(HtmlHelper.toPlainText(r.data?.contents))],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(r?.data?.page.title ?? widget.title ?? 'help_title'.tr),
      ),
      body: body,
    );
  }
}
