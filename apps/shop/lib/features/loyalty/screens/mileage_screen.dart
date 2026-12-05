import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/loyalty/controllers/loyalty_controller.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/widgets/grade_card_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-14 grade and points: grade card, balance, points expiring within 30 days, history (pages of 20). 1 point = 1 won.
class MileageScreen extends StatefulWidget {
  const MileageScreen({super.key});

  @override
  State<MileageScreen> createState() => _MileageScreenState();
}

class _MileageScreenState extends State<MileageScreen> {
  final LoyaltyController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.history.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('mil_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<MileageEntryModel>(
        paginator: _controller.history,
        grid: false,
        emptyMessage: 'mil_empty'.tr,
        headers: const [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeDefault,
              Dimensions.paddingSizeDefault,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [GradeCardWidget(), _BalanceCard()],
              ),
            ),
          ),
        ],
        itemBuilder: (context, e) => _EntryTile(entry: e),
      ),
    ),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) => GetBuilder<LoyaltyController>(
    builder: (c) {
      final s = c.statement;
      if (s == null) return const SizedBox.shrink();
      return Card(
        child: ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: Text(
            'mil_balance'.trParams({'n': '${s.balance}'}),
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
          subtitle: s.expiringSoon > 0
              ? Text(
                  'mil_expiring'.trParams({'n': '${s.expiringSoon}'}),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              : null,
        ),
      );
    },
  );
}

class _EntryTile extends StatelessWidget {
  final MileageEntryModel entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = MileageType.labelKey(entry.type);
    final positive = entry.points >= 0;
    return ListTile(
      title: Text(label?.tr ?? entry.type ?? '-'),
      subtitle: Text(
        [
          entry.orderNo,
          entry.reason,
          DateConverterHelper.dateToDisplay(entry.createdDate),
        ].where((s) => s != null && s.isNotEmpty).join(' · '),
      ),
      trailing: Text(
        '${entry.points > 0 ? '+' : ''}${entry.points}',
        style: robotoBold.copyWith(
          color: positive ? scheme.primary : scheme.error,
        ),
      ),
    );
  }
}
