import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/notice/controllers/notice_controller.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/widgets/notice_tile_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// Shop notices (G-06, FR-CS-002): pinned first then newest, filter by kind, paged.
class NoticeListScreen extends StatefulWidget {
  const NoticeListScreen({super.key});

  @override
  State<NoticeListScreen> createState() => _NoticeListScreenState();
}

class _NoticeListScreenState extends State<NoticeListScreen> {
  final NoticeController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.notices.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('notice_title'.tr)),
    body: GetBuilder<NoticeController>(
      builder: (c) => PaginatedListWidget<NoticeModel>(
        paginator: c.notices,
        grid: false,
        emptyMessage: 'notice_empty'.tr,
        headers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeExtraSmall,
                ),
                children: [
                  for (final kind in [null, ...NoticeKind.values])
                    Padding(
                      padding: const EdgeInsets.only(
                        right: Dimensions.paddingSizeSmall,
                      ),
                      child: ChoiceChip(
                        label: Text(
                          kind == null
                              ? 'notice_kind_all'.tr
                              : NoticeKind.labelKey(kind).tr,
                        ),
                        selected: c.kind == kind,
                        onSelected: (_) => c.setKind(kind),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        itemBuilder: (context, n) => Card(
          color: n.important
              ? Theme.of(context).colorScheme.errorContainer
                    .withValues(alpha: 0.35)
              : null,
          child: NoticeTileWidget(notice: n),
        ),
      ),
    ),
  );
}
