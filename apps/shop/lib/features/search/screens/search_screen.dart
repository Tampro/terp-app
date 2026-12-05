import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/item/controllers/item_controller.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/item/widgets/item_card_widget.dart';
import 'package:homeplus_express/features/search/controllers/search_controller.dart';
import 'package:homeplus_express/features/search/domain/services/search_service.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-06 search tab: popular keywords, recent searches and recently viewed while nothing is searched.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _text = TextEditingController();
  final ShopSearchController _controller = Get.find();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _run(String q) {
    _text.text = q;
    _controller.submit(q);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: TextField(
        controller: _text,
        textInputAction: TextInputAction.search,
        maxLength: SearchService.maxLength,
        decoration: InputDecoration(
          hintText: 'search_placeholder'.tr,
          border: InputBorder.none,
          counterText: '',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ListenableBuilder(
            listenable: _text,
            builder: (_, _) => _text.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'search_clear'.tr,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _text.clear();
                      _controller.clearQuery();
                    },
                  ),
          ),
        ),
        onChanged: _controller.onTextChanged,
        onSubmitted: _controller.submit,
      ),
    ),
    body: GetBuilder<StoreController>(
      builder: (store) => !store.hasStore
          ? const ChooseStoreWidget()
          : GetBuilder<ShopSearchController>(
              builder: (c) => PaginatedListWidget<ItemModel>(
                paginator: c.results,
                emptyMessage: 'search_empty'.tr,
                headers: [
                  const SliverToBoxAdapter(child: StoreBarWidget()),
                  if (c.correctedQuery != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Dimensions.paddingSizeDefault,
                          Dimensions.paddingSizeSmall,
                          Dimensions.paddingSizeDefault,
                          0,
                        ),
                        child: Text(
                          'search_corrected'.trParams({'q': c.correctedQuery!}),
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
                idle: c.query.isEmpty ? _Suggestions(onRun: _run) : null,
                itemBuilder: (_, item) => ItemCardWidget(item: item),
              ),
            ),
    ),
  );
}

class _Suggestions extends StatelessWidget {
  final void Function(String) onRun;
  const _Suggestions({required this.onRun});

  @override
  Widget build(BuildContext context) => GetBuilder<ShopSearchController>(
    builder: (c) => GetBuilder<ItemController>(
      builder: (items) => Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (c.recentSearches.isNotEmpty) ...[
              _Title(text: 'search_recent'.tr, onClear: c.clearRecentSearches),
              Wrap(
                spacing: Dimensions.paddingSizeSmall,
                children: [
                  for (final q in c.recentSearches)
                    InputChip(
                      label: Text(q),
                      onPressed: () => onRun(q),
                      onDeleted: () => c.removeRecentSearch(q),
                      deleteButtonTooltipMessage: 'search_remove'.tr,
                    ),
                ],
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
            ],
            if (c.popularKeywords.isNotEmpty) ...[
              _Title(text: 'search_popular'.tr),
              Wrap(
                spacing: Dimensions.paddingSizeSmall,
                children: [
                  for (final k in c.popularKeywords.take(10))
                    ActionChip(
                      avatar: k.rank == null
                          ? null
                          : Text('${k.rank}', style: robotoBold),
                      label: Text(k.keyword!),
                      onPressed: () => onRun(k.keyword!),
                    ),
                ],
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
            ],
            if (items.recentItems.isNotEmpty) ...[
              _Title(text: 'recent_viewed'.tr, onClear: items.clearRecentItems),
              Wrap(
                spacing: Dimensions.paddingSizeSmall,
                children: [
                  for (final r in items.recentItems)
                    ActionChip(
                      label: Text(r.name),
                      onPressed: () =>
                          Get.toNamed(RouteHelper.getItemRoute(r.id)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  final String text;
  final VoidCallback? onClear;
  const _Title({required this.text, this.onClear});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(text, style: robotoBold)),
      if (onClear != null)
        TextButton(onPressed: onClear, child: Text('recent_clear'.tr)),
    ],
  );
}
