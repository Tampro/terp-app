import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/review/controllers/review_controller.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/widgets/review_card_widget.dart';
import 'package:homeplus_express/features/review/widgets/reviewable_card_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// C-13 two tabs: items I can still review (with the last day to write) and my reviews: edit (once, within 7 days: the
/// backend says REV_005 otherwise) and delete. Reviews are also written from a delivered order's lines (order detail).
class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final ReviewController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.reviewable.refresh();
    _controller.mine.refresh();
  }

  Future<void> _delete(ReviewModel r) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        content: Text('rv_delete_confirm'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_delete'.tr),
          ),
        ],
      ),
    );
    if (ok == true) await _controller.delete(r);
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: Text('rv_mine'.tr),
        bottom: TabBar(
          tabs: [
            Tab(text: 'rv_tab_reviewable'.tr),
            Tab(text: 'rv_tab_written'.tr),
          ],
        ),
      ),
      body: MemberGateWidget(
        builder: (_) => TabBarView(
          children: [
            PaginatedListWidget<ReviewableModel>(
              paginator: _controller.reviewable,
              grid: false,
              emptyMessage: 'rv_reviewable_empty'.tr,
              itemBuilder: (context, i) => ReviewableCardWidget(item: i),
            ),
            PaginatedListWidget<ReviewModel>(
              paginator: _controller.mine,
              grid: false,
              emptyMessage: 'rv_mine_empty'.tr,
              itemBuilder: (context, r) => ReviewCardWidget(
                review: r,
                showItem: true,
                actions: [
                  if (r.id != null && !r.isHidden)
                    TextButton(
                      onPressed: () => Get.toNamed(
                        RouteHelper.getReviewWriteRoute(
                          id: r.id,
                          itemName: r.itemName,
                          rating: r.rating,
                          content: r.content,
                        ),
                      ),
                      child: Text('common_edit'.tr),
                    ),
                  if (r.id != null)
                    TextButton(
                      onPressed: () => _delete(r),
                      child: Text('common_delete'.tr),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
