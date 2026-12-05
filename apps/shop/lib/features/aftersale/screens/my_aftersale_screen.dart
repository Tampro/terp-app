import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/aftersale/controllers/aftersale_controller.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/features/aftersale/widgets/aftersale_request_card_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-12 my returns and exchanges across orders (My page): one tab each, paged, newest first, optional status filter.
/// A card opens the request's detail.
class MyAftersaleScreen extends StatefulWidget {
  const MyAftersaleScreen({super.key});

  @override
  State<MyAftersaleScreen> createState() => _MyAftersaleScreenState();
}

class _MyAftersaleScreenState extends State<MyAftersaleScreen> {
  final AftersaleController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    for (final p in _controller.mine.values) {
      p.refresh();
    }
  }

  Widget _filters(AftersaleKind kind) => SliverToBoxAdapter(
    child: GetBuilder<AftersaleController>(
      builder: (c) {
        final selected = c.statusFilter[kind];
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeSmall,
            Dimensions.paddingSizeDefault,
            0,
          ),
          child: Row(
            children: [
              for (final s in [null, ...AftersaleStatus.forKind(kind)])
                Padding(
                  padding: const EdgeInsets.only(
                    right: Dimensions.paddingSizeExtraSmall,
                  ),
                  child: ChoiceChip(
                    label: Text(
                      s == null
                          ? 'as_filter_all'.tr
                          : AftersaleStatus.labelKey(s)!.tr,
                    ),
                    selected: selected == s,
                    onSelected: (_) => c.setStatusFilter(kind, s),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: AftersaleKind.values.length,
    child: Scaffold(
      appBar: AppBar(
        title: Text('as_mine_title'.tr),
        bottom: TabBar(
          tabs: [
            for (final k in AftersaleKind.values) Tab(text: k.labelKey.tr),
          ],
        ),
      ),
      body: MemberGateWidget(
        builder: (_) => TabBarView(
          children: [
            for (final k in AftersaleKind.values)
              PaginatedListWidget<AftersaleRequestModel>(
                paginator: _controller.mine[k]!,
                grid: false,
                headers: [_filters(k)],
                emptyMessage: 'as_mine_empty'.tr,
                itemBuilder: (context, r) =>
                    AftersaleRequestCardWidget(request: r, showOrder: true),
              ),
          ],
        ),
      ),
    ),
  );
}
