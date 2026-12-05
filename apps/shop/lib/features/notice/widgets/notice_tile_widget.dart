import 'package:get/get.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One notice row: pinned icon, "important" label (red, as on the live site), kind, title and date.
class NoticeTileWidget extends StatelessWidget {
  final NoticeModel notice;
  final bool dense;
  const NoticeTileWidget({super.key, required this.notice, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      dense: dense,
      minTileHeight: Dimensions.touchTarget,
      leading: notice.pinned
          ? Icon(
              Icons.push_pin,
              color: scheme.primary,
              semanticLabel: 'notice_pinned'.tr,
            )
          : null,
      title: Text.rich(
        TextSpan(
          children: [
            if (notice.important)
              TextSpan(
                text: '[${'notice_important'.tr}] ',
                style: robotoBold.copyWith(color: scheme.error),
              ),
            TextSpan(text: notice.title ?? '-'),
          ],
        ),
        maxLines: dense ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        style: notice.important || notice.pinned ? robotoMedium : null,
      ),
      subtitle: dense
          ? null
          : Text(
              '${NoticeKind.labelKey(notice.kind).tr} · '
              '${NoticeService.postedLabel(notice)}',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
      trailing: const Icon(Icons.chevron_right),
      onTap: notice.id == null
          ? null
          : () => Get.toNamed(RouteHelper.getNoticeDetailRoute(notice.id!)),
    );
  }
}
