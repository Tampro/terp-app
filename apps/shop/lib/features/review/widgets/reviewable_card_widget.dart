import 'package:get/get.dart';
import 'package:homeplus_express/features/review/domain/models/review_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// An item I can still review: name, order, delivery date, the last day to write and the "write a review" button.
class ReviewableCardWidget extends StatelessWidget {
  final ReviewableModel item;
  const ReviewableCardWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final i = item;
    final canWrite = i.orderNo != null && i.itemId != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${i.itemName ?? '-'} × ${i.quantity}', style: robotoBold),
            Text(
              [
                i.orderNo,
                i.storeName,
                DateConverterHelper.dateToDisplay(i.deliveredAt),
              ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
              style: muted,
            ),
            if (i.reviewableUntil != null)
              Text(
                'rv_until'.trParams({
                  'date': DateConverterHelper.localDateToDisplay(
                    i.reviewableUntil,
                  ),
                }),
                style: TextStyle(color: scheme.primary),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.rate_review_outlined),
                label: Text('rv_write'.tr),
                onPressed: canWrite
                    ? () => Get.toNamed(
                        RouteHelper.getReviewWriteRoute(
                          orderNo: i.orderNo,
                          itemId: i.itemId,
                          itemName: i.itemName,
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
