import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/domain/services/review_service_interface.dart';
import 'package:homeplus_express/features/review/widgets/review_card_widget.dart';
import 'package:homeplus_express/features/review/widgets/review_summary_widget.dart';
import 'package:homeplus_express/helper/paginator.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-13 all reviews of an item: summary (average, per rating) and the list by [ReviewSort]. Members only (ORD_001).
class ItemReviewsScreen extends StatefulWidget {
  final String itemId;
  const ItemReviewsScreen({super.key, required this.itemId});

  @override
  State<ItemReviewsScreen> createState() => _ItemReviewsScreenState();
}

class _ItemReviewsScreenState extends State<ItemReviewsScreen> {
  final ReviewServiceInterface _service = Get.find();
  ReviewSort _sort = ReviewSort.newest;
  ReviewSummaryModel? _summary;
  late final Paginator<ReviewModel> _list = Paginator(_page);

  Future<ApiResult<IPage<ReviewModel>>> _page(int page) async {
    final r = await _service.getForItem(widget.itemId, page, sort: _sort);
    if (r.isSuccess && page == 0 && mounted) {
      setState(() => _summary = r.data?.summary);
    }
    return ApiResult(
      statusCode: r.statusCode,
      result: r.result,
      code: r.code,
      message: r.message,
      errors: r.errors,
      data: r.data?.reviews,
    );
  }

  @override
  void initState() {
    super.initState();
    _list.refresh();
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  void _setSort(ReviewSort? s) {
    if (s == null || s == _sort) return;
    setState(() => _sort = s);
    _list.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('rv_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<ReviewModel>(
        paginator: _list,
        grid: false,
        emptyMessage: 'rv_empty'.tr,
        headers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeDefault,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_summary != null)
                    ReviewSummaryWidget(summary: _summary!, detailed: true),
                  Align(
                    alignment: Alignment.centerRight,
                    child: DropdownButton<ReviewSort>(
                      value: _sort,
                      onChanged: _setSort,
                      items: [
                        for (final s in ReviewSort.values)
                          DropdownMenuItem(
                            value: s,
                            child: Text(s.labelKey.tr),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        itemBuilder: (context, r) => ReviewCardWidget(review: r),
      ),
    ),
  );
}
