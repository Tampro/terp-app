import 'package:get/get.dart';
import 'package:homeplus_express/features/inquiry/domain/models/inquiry_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One public product question with its answer; someone else's secret question shows only that it is secret.
class QuestionTileWidget extends StatelessWidget {
  final QuestionModel question;
  const QuestionTileWidget({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final q = question;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                q.authorName,
                DateConverterHelper.dateToDisplay(q.createdDate),
                InquiryStatus.labelKey(q.status)?.tr,
              ].where((s) => s != null && s.isNotEmpty).join(' · '),
              style: muted,
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            if (q.isMasked)
              Row(
                children: [
                  const Icon(Icons.lock_outline, size: 16),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Text('iq_secret_hidden'.tr, style: muted),
                ],
              )
            else
              Text(q.body ?? ''),
            if (q.answer != null) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text('iq_answer'.tr, style: robotoBold),
              Text(q.answer!),
            ],
          ],
        ),
      ),
    );
  }
}
