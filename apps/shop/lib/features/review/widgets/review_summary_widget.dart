import 'package:get/get.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/features/review/widgets/star_rating_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Average and count; [detailed] adds one bar per rating 5 → 1.
class ReviewSummaryWidget extends StatelessWidget {
  final ReviewSummaryModel summary;
  final bool detailed;
  const ReviewSummaryWidget({
    super.key,
    required this.summary,
    this.detailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StarRatingWidget(rating: s.average.round(), size: 20),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Text(
              'rv_summary'.trParams({
                'avg': s.average.toStringAsFixed(1),
                'n': '${s.count}',
              }),
              style: robotoBold,
            ),
          ],
        ),
        if (detailed && s.count > 0)
          for (var star = 5; star >= 1; star--)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: Dimensions.paddingSizeExtraSmall / 2,
              ),
              child: Row(
                children: [
                  SizedBox(width: 24, child: Text('$star')),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (s.countByRating[star] ?? 0) / s.count,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${s.countByRating[star] ?? 0}',
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
