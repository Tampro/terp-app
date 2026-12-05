import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/preferences/controllers/preferences_controller.dart';
import 'package:homeplus_express/features/preferences/widgets/consent_history_tile_widget.dart';
import 'package:homeplus_express/util/material.dart';

/// AP-04 marketing-consent history, newest first.
class ConsentHistoryScreen extends StatefulWidget {
  const ConsentHistoryScreen({super.key});

  @override
  State<ConsentHistoryScreen> createState() => _ConsentHistoryScreenState();
}

class _ConsentHistoryScreenState extends State<ConsentHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<PreferencesController>().loadHistory();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('pref_history'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<PreferencesController>(
        builder: (c) {
          final rows = c.history;
          if (rows == null || (c.historyLoading && rows.isEmpty)) {
            if (c.historyFailed) {
              return StateMessageWidget(
                message: 'common_error'.tr,
                icon: Icons.error_outline,
                onRetry: c.loadHistory,
              );
            }
            return const Center(child: CustomLoaderWidget());
          }
          return RefreshIndicator(
            onRefresh: c.loadHistory,
            child: rows.isEmpty
                ? StateMessageWidget(message: 'pref_history_empty'.tr)
                : ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) =>
                        ConsentHistoryTileWidget(row: rows[i]),
                  ),
          );
        },
      ),
    ),
  );
}
