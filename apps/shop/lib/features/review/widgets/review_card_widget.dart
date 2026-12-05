import 'package:get/get.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/widgets/star_rating_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One review. [showItem] shows the item name (my reviews); [actions] are the edit / delete buttons of my own.
class ReviewCardWidget extends StatelessWidget {
  final ReviewModel review;
  final bool showItem;
  final List<Widget> actions;

  const ReviewCardWidget({
    super.key,
    required this.review,
    this.showItem = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final r = review;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showItem && r.itemName != null)
              Text(r.itemName!, style: robotoBold),
            Row(
              children: [
                StarRatingWidget(rating: r.rating),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Text(
                    [
                      r.author,
                      DateConverterHelper.dateToDisplay(r.createdDate),
                      if (r.edited) 'rv_edited'.tr,
                      if (r.boughtAgain) 'rv_bought_again'.tr,
                    ].where((s) => s != null && s.isNotEmpty).join(' · '),
                    style: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(r.content ?? ''),
            if (r.isHidden)
              Text(
                'rv_hidden'.trParams({'reason': r.hideReason ?? '-'}),
                style: TextStyle(color: scheme.error),
              ),
            if (actions.isNotEmpty)
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          ],
        ),
      ),
    );
  }
}
