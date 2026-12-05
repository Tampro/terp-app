import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/helper/paginator.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// Paged grid / list over a [Paginator]: loads the next page near the end, pull-to-refresh, loading / error / empty
/// states. [headers] are slivers above the items (store bar, search box…).
class PaginatedListWidget<T> extends StatefulWidget {
  final Paginator<T> paginator;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final List<Widget> headers;
  final String? emptyMessage;

  /// Grid of cards (2+ columns by width) when true, a plain list otherwise.
  final bool grid;
  final double gridChildAspectRatio;

  /// Shown instead of the states while nothing was asked yet (items null, not loading, no error).
  final Widget? idle;

  const PaginatedListWidget({
    super.key,
    required this.paginator,
    required this.itemBuilder,
    this.headers = const [],
    this.emptyMessage,
    this.grid = true,
    this.gridChildAspectRatio = 0.58,
    this.idle,
  });

  @override
  State<PaginatedListWidget<T>> createState() => _PaginatedListWidgetState<T>();
}

class _PaginatedListWidgetState<T> extends State<PaginatedListWidget<T>> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 400) widget.paginator.loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.paginator,
    builder: (context, _) {
      final p = widget.paginator;
      final items = p.items;
      final List<Widget> body;
      if (items == null && p.isLoading) {
        body = [
          const SliverFillRemaining(
            hasScrollBody: false,
            child: CustomShimmerListWidget(),
          ),
        ];
      } else if (items == null && p.error != null) {
        body = [
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: p.error!.isNetworkError
                  ? 'common_offline'.tr
                  : (p.error!.message ?? 'common_error'.tr),
              onRetry: p.refresh,
            ),
          ),
        ];
      } else if (items == null) {
        body = [
          if (widget.idle != null)
            SliverToBoxAdapter(child: widget.idle)
          else
            const SliverToBoxAdapter(child: SizedBox.shrink()),
        ];
      } else if (items.isEmpty) {
        body = [
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateMessageWidget(
              message: widget.emptyMessage ?? 'item_empty'.tr,
            ),
          ),
        ];
      } else {
        body = [
          SliverPadding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            sliver: widget.grid
                ? SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      mainAxisSpacing: Dimensions.paddingSizeDefault,
                      crossAxisSpacing: Dimensions.paddingSizeSmall,
                      childAspectRatio: widget.gridChildAspectRatio,
                    ),
                    itemCount: items.length,
                    itemBuilder: (c, i) => widget.itemBuilder(c, items[i]),
                  )
                : SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (c, i) => widget.itemBuilder(c, items[i]),
                  ),
          ),
          if (p.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (p.error != null)
            SliverToBoxAdapter(
              child: Center(
                child: TextButton(
                  onPressed: p.loadMore,
                  child: Text('common_retry'.tr),
                ),
              ),
            ),
        ];
      }
      return RefreshIndicator(
        onRefresh: p.refresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [...widget.headers, ...body],
        ),
      );
    },
  );
}
