import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/support/controllers/support_controller.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/helper/html_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';
import 'package:url_launcher/url_launcher.dart';

/// C-19 customer centre (no login): contact and answer time, FAQ with keyword search and paging, the portal's pages.
/// Without a portal the customer is sent to the 1:1 question.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final SupportController _controller = Get.find();
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = _controller.keyword;
    _controller.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Opens the dialler / mail app; without one (or when it refuses) the value is copied instead.
  Future<void> _contact(Uri uri, String value) async {
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {
      opened = false;
    }
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: value));
    showCustomSnackBar(
      'help_copied'.trParams({'value': value}),
      isError: false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('help_title'.tr)),
    body: GetBuilder<SupportController>(
      builder: (c) {
        if (c.isLoading && c.slug == null) return const CustomLoaderWidget();
        if (c.noPortal) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: StateMessageWidget(message: 'help_no_portal'.tr)),
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: CustomButtonWidget(
                  buttonText: 'iq_ask_one_to_one'.tr,
                  onPressed: () =>
                      Get.toNamed(RouteHelper.getInquiryAskRoute()),
                ),
              ),
            ],
          );
        }
        return PaginatedListWidget<FaqModel>(
          paginator: c.faqs,
          grid: false,
          emptyMessage: 'help_no_faq'.tr,
          headers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                0,
              ),
              sliver: SliverToBoxAdapter(child: _header(context, c)),
            ),
          ],
          itemBuilder: (context, f) => Card(
            child: ExpansionTile(
              title: Text(f.title ?? '-'),
              subtitle: f.categoryName?.isNotEmpty == true
                  ? Text(
                      f.categoryName!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    )
                  : null,
              childrenPadding: const EdgeInsets.all(
                Dimensions.paddingSizeDefault,
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [SelectableText(HtmlHelper.toPlainText(f.description))],
            ),
          ),
        );
      },
    ),
  );

  Widget _header(BuildContext context, SupportController c) {
    final p = c.portal;
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p != null) ...[
          if (p.brandName != null)
            Text(
              p.brandName!,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
          if (p.responseTime?.isNotEmpty == true)
            Text(
              'help_response_time'.trParams({'time': p.responseTime!}),
              style: muted,
            ),
          if (p.phone?.isNotEmpty == true)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone_outlined),
              title: Text(p.phone!),
              trailing: const Icon(Icons.call),
              onTap: () => _contact(
                Uri(
                  scheme: 'tel',
                  path: p.phone!.replaceAll(RegExp(r'[^0-9+]'), ''),
                ),
                p.phone!,
              ),
              subtitle: p.openingHours != null && p.closingHours != null
                  ? Text('${p.openingHours} – ${p.closingHours}')
                  : null,
            ),
          if (p.email?.isNotEmpty == true)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline),
              title: Text(p.email!),
              trailing: const Icon(Icons.send_outlined),
              onTap: () =>
                  _contact(Uri(scheme: 'mailto', path: p.email!), p.email!),
            ),
          if (p.pages.isNotEmpty) ...[
            Text('help_pages'.tr, style: robotoBold),
            for (final page in p.pages)
              if (page.slug != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(page.title ?? page.slug!),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.toNamed(
                    RouteHelper.getSupportPageRoute(
                      c.slug!,
                      page.slug!,
                      title: page.title,
                    ),
                  ),
                ),
          ],
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.campaign_outlined),
          title: Text('notice_title'.tr),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Get.toNamed(RouteHelper.getNoticesRoute()),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Text('help_faq'.tr, style: robotoBold),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: c.search,
          decoration: InputDecoration(
            hintText: 'help_search_faq'.tr,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
          ),
        ),
        if (c.categories.isNotEmpty)
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                vertical: Dimensions.paddingSizeExtraSmall,
              ),
              children: [
                _categoryChip(c, null, 'help_faq_all'.tr),
                for (final cat in c.categories)
                  if (cat.id != null) _categoryChip(c, cat.id, cat.name ?? '-'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _categoryChip(SupportController c, String? id, String label) =>
      Padding(
        padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
        child: ChoiceChip(
          label: Text(label),
          selected: c.categoryId == id,
          onSelected: (_) => c.selectCategory(id),
        ),
      );
}
