import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/features/inquiry/domain/services/inquiry_service_interface.dart';
import 'package:homeplus_express/features/inquiry/widgets/question_tile_widget.dart';
import 'package:homeplus_express/helper/paginator.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// C-13 product Q&A of an item (public questions, masked names, newest first) and "ask about this item".
class ItemQuestionsScreen extends StatefulWidget {
  final String itemId;
  final String? storeId;
  final String? itemName;
  const ItemQuestionsScreen({
    super.key,
    required this.itemId,
    this.storeId,
    this.itemName,
  });

  @override
  State<ItemQuestionsScreen> createState() => _ItemQuestionsScreenState();
}

class _ItemQuestionsScreenState extends State<ItemQuestionsScreen> {
  final InquiryServiceInterface _service = Get.find();
  late final Paginator<QuestionModel> _list = Paginator(
    (page) => _service.getItemQuestions(widget.itemId, page),
  );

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

  Future<void> _ask() async {
    final sent = await Get.toNamed(
      RouteHelper.getInquiryAskRoute(
        kind: InquiryKind.product,
        storeId: widget.storeId,
        itemId: widget.itemId,
        itemName: widget.itemName,
      ),
    );
    if (sent == true) _list.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('iq_product_questions'.tr)),
    floatingActionButton: widget.storeId == null
        ? null
        : FloatingActionButton.extended(
            onPressed: _ask,
            icon: const Icon(Icons.edit_outlined),
            label: Text('iq_ask_product'.tr),
          ),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<QuestionModel>(
        paginator: _list,
        grid: false,
        emptyMessage: 'iq_no_questions'.tr,
        itemBuilder: (context, q) => QuestionTileWidget(question: q),
      ),
    ),
  );
}
