import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/notice/controllers/notice_controller.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One notice; the body is plain text (store-service does not send HTML).
class NoticeDetailScreen extends StatefulWidget {
  final String noticeId;
  const NoticeDetailScreen({super.key, required this.noticeId});

  @override
  State<NoticeDetailScreen> createState() => _NoticeDetailScreenState();
}

class _NoticeDetailScreenState extends State<NoticeDetailScreen> {
  final NoticeController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.loadDetail(widget.noticeId);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('notice_title'.tr)),
    body: GetBuilder<NoticeController>(
      builder: (c) {
        if (c.detailLoading) return const CustomLoaderWidget();
        final n = c.detail;
        if (n == null || n.id != widget.noticeId) {
          final error = c.detailError;
          return StateMessageWidget(
            icon: Icons.campaign_outlined,
            message: error == null || error.code == NoticeService.notFoundCode
                ? 'notice_not_found'.tr
                : error.isNetworkError
                ? 'common_offline'.tr
                : (error.message ?? 'common_error'.tr),
            onRetry: error == null || error.code == NoticeService.notFoundCode
                ? null
                : () => c.loadDetail(widget.noticeId),
          );
        }
        final scheme = Theme.of(context).colorScheme;
        return ListView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          children: [
            Wrap(
              spacing: Dimensions.paddingSizeSmall,
              children: [
                Chip(
                  label: Text(NoticeKind.labelKey(n.kind).tr),
                  visualDensity: VisualDensity.compact,
                ),
                if (n.important)
                  Chip(
                    label: Text(
                      'notice_important'.tr,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    backgroundColor: scheme.errorContainer,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              n.title ?? '-',
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              NoticeService.postedLabel(n),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const Divider(height: Dimensions.paddingSizeLarge),
            SelectableText(n.body ?? ''),
          ],
        );
      },
    ),
  );
}
