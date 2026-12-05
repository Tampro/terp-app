import 'package:get/get.dart';
import 'package:homeplus_express/features/loyalty/controllers/loyalty_controller.dart';
import 'package:homeplus_express/features/loyalty/domain/models/loyalty_model.dart';
import 'package:homeplus_express/features/loyalty/domain/services/loyalty_service.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// My grade (FAMILY until computed), what is missing for the next one, and the running period. Hidden when the grade
/// cannot be read. Loads on first build.
class GradeCardWidget extends StatefulWidget {
  const GradeCardWidget({super.key});

  @override
  State<GradeCardWidget> createState() => _GradeCardWidgetState();
}

class _GradeCardWidgetState extends State<GradeCardWidget> {
  @override
  void initState() {
    super.initState();
    Get.find<LoyaltyController>().getGrade();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<LoyaltyController>(
    builder: (c) {
      final g = c.grade;
      final label = Grade.labelKey(g?.grade);
      if (g == null || label == null) return const SizedBox.shrink();
      final muted = TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );
      final next = g.next;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('grade_title'.tr, style: muted),
              Text(
                label.tr,
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeExtraLarge,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              if (next != null)
                Text(
                  LoyaltyService.nextHintKey(next).trParams({
                    'grade': (Grade.labelKey(next.grade) ?? '-').tr,
                    'amount': PriceConverterHelper.convertPrice(
                      next.spendMissing,
                    ),
                    'n': '${next.ordersMissing}',
                  }),
                )
              else
                Text('grade_top'.tr),
              Text(
                'grade_running'.trParams({
                  'amount': PriceConverterHelper.convertPrice(g.runningSpend),
                  'n': '${g.runningOrders}',
                }),
                style: muted,
              ),
            ],
          ),
        ),
      );
    },
  );
}
