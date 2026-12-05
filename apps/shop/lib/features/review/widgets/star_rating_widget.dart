import 'package:get/get.dart';
import 'package:homeplus_express/util/material.dart';

/// 1–5 stars; tappable when [onChanged] is set (48 dp targets, labelled for screen readers).
class StarRatingWidget extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  const StarRatingWidget({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final stars = [
      for (var i = 1; i <= 5; i++)
        onChanged == null
            ? Icon(
                i <= rating ? Icons.star : Icons.star_border,
                size: size,
                color: color,
              )
            : IconButton(
                tooltip: 'rv_stars'.trParams({'n': '$i'}),
                onPressed: () => onChanged!(i),
                icon: Icon(
                  i <= rating ? Icons.star : Icons.star_border,
                  size: size,
                  color: color,
                ),
              ),
    ];
    final row = Row(mainAxisSize: MainAxisSize.min, children: stars);
    return onChanged == null
        ? Semantics(
            label: 'rv_stars'.trParams({'n': '$rating'}),
            child: ExcludeSemantics(child: row),
          )
        : row;
  }
}
