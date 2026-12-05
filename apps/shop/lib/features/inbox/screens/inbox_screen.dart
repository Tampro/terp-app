import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/inbox/controllers/inbox_controller.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Customer inbox (AP-02, C-15): orders / benefits / customer service tabs with unread badges.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final InboxController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    for (final p in _controller.lists.values) {
      p.refresh();
    }
    _controller.refreshUnread();
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: InboxTab.values.length,
    child: GetBuilder<InboxController>(
      builder: (c) => Scaffold(
        appBar: AppBar(
          title: Text('inbox_title'.tr),
          actions: [
            Builder(
              builder: (context) => TextButton(
                onPressed: () => c.readAll(
                  InboxTab.values[DefaultTabController.of(context).index],
                ),
                child: Text('inbox_read_all'.tr),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              for (final tab in InboxTab.values)
                Tab(
                  child: Badge(
                    isLabelVisible: c.unread.of(tab) > 0,
                    label: Text('${c.unread.of(tab)}'),
                    child: Text(InboxTab.labelKey(tab).tr),
                  ),
                ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final tab in InboxTab.values)
              RefreshIndicator(
                onRefresh: () async {
                  await c.lists[tab]!.refresh();
                  await c.refreshUnread();
                },
                child: PaginatedListWidget<InboxEntryModel>(
                  paginator: c.lists[tab]!,
                  grid: false,
                  emptyMessage: 'inbox_empty'.tr,
                  itemBuilder: (context, e) =>
                      _EntryTile(entry: e, onTap: () => c.open(tab, e)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _EntryTile extends StatelessWidget {
  final InboxEntryModel entry;
  final VoidCallback onTap;
  const _EntryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: entry.read ? null : scheme.primaryContainer.withValues(alpha: 0.3),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          entry.read
              ? Icons.notifications_none
              : Icons.notifications_active_outlined,
          color: entry.read ? scheme.outline : scheme.primary,
        ),
        title: Text(
          entry.title ?? '',
          style: entry.read ? robotoRegular : robotoMedium,
        ),
        subtitle: Text(
          [
            entry.body,
            DateConverterHelper.dateToDisplay(entry.createdAt),
          ].where((s) => s != null && s.isNotEmpty).join('\n'),
        ),
        isThreeLine: (entry.body ?? '').isNotEmpty,
      ),
    );
  }
}
