import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/inquiry/controllers/inquiry_controller.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// C-13 my questions (1:1 and product), newest first; the button asks a new 1:1 question.
class InquiryListScreen extends StatefulWidget {
  const InquiryListScreen({super.key});

  @override
  State<InquiryListScreen> createState() => _InquiryListScreenState();
}

class _InquiryListScreenState extends State<InquiryListScreen> {
  final InquiryController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.mine.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('iq_mine'.tr)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => Get.toNamed(RouteHelper.getInquiryAskRoute()),
      icon: const Icon(Icons.edit_outlined),
      label: Text('iq_ask_one_to_one'.tr),
    ),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<InquiryModel>(
        paginator: _controller.mine,
        grid: false,
        emptyMessage: 'iq_mine_empty'.tr,
        itemBuilder: (context, q) {
          final kind = InquiryKind.fromApi(q.kind);
          final status = InquiryStatus.labelKey(q.status)?.tr ?? '';
          return Card(
            child: ListTile(
              title: Text(
                q.title ?? q.itemName ?? q.body ?? '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [
                  kind?.labelKey.tr,
                  DateConverterHelper.dateToDisplay(q.createdDate),
                ].where((s) => s != null && s.isNotEmpty).join(' · '),
              ),
              trailing: Text(status),
              onTap: q.id == null
                  ? null
                  : () => Get.toNamed(RouteHelper.getInquiryDetailRoute(q.id!)),
            ),
          );
        },
      ),
    ),
  );
}
