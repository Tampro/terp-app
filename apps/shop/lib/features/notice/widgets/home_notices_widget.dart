import 'package:get/get.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/services/notice_service.dart';
import 'package:homeplus_express/features/notice/widgets/notice_tile_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Home header notices (FR-HOME-004): up to 3 pinned notices from the home, with "more" → the notice list.
class HomeNoticesWidget extends StatelessWidget {
  final List<NoticeModel> notices;
  const HomeNoticesWidget({super.key, required this.notices});

  @override
  Widget build(BuildContext context) {
    final shown = NoticeService.forHome(notices, DateTime.now());
    if (shown.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault),
            child: Row(
              children: [
                const Icon(Icons.campaign_outlined, size: 20),
                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                Expanded(child: Text('notice_title'.tr, style: robotoBold)),
                TextButton(
                  onPressed: () => Get.toNamed(RouteHelper.getNoticesRoute()),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      Dimensions.touchTarget,
                      Dimensions.touchTarget,
                    ),
                  ),
                  child: Text('notice_more'.tr),
                ),
              ],
            ),
          ),
          for (final n in shown) NoticeTileWidget(notice: n, dense: true),
        ],
      ),
    );
  }
}
