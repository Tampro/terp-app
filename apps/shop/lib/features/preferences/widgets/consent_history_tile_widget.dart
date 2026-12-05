import 'package:get/get.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// One consent change: channel, agreed / withdrawn, where, when and the terms version.
class ConsentHistoryTileWidget extends StatelessWidget {
  final ConsentHistoryModel row;
  const ConsentHistoryTileWidget({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final version = row.termsVersion;
    return ListTile(
      leading: Icon(
        row.agreed ? Icons.check_circle_outline : Icons.remove_circle_outline,
        color: row.agreed ? scheme.primary : scheme.onSurfaceVariant,
      ),
      title: Text(
        '${row.channel.labelKey.tr} · '
        '${(row.agreed ? 'pref_agreed' : 'pref_withdrawn').tr}',
      ),
      subtitle: Text(
        [
          DateConverterHelper.dateTimeToDisplay(row.changedAt),
          row.source.labelKey.tr,
          if (version != null && version.isNotEmpty)
            'pref_terms_version'.trParams({'version': version}),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
}
