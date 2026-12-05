import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// Pulsing placeholder box (no shimmer package).
class CustomShimmerWidget extends StatefulWidget {
  final double height;
  final double? width;
  const CustomShimmerWidget({super.key, required this.height, this.width});

  @override
  State<CustomShimmerWidget> createState() => _CustomShimmerWidgetState();
}

class _CustomShimmerWidgetState extends State<CustomShimmerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_controller),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
      ),
    );
  }
}

/// A column of shimmer rows for list loading states.
class CustomShimmerListWidget extends StatelessWidget {
  final int count;
  final double itemHeight;
  const CustomShimmerListWidget({
    super.key,
    this.count = 6,
    this.itemHeight = 56,
  });

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
    itemCount: count,
    separatorBuilder: (_, _) =>
        const SizedBox(height: Dimensions.paddingSizeSmall),
    itemBuilder: (_, _) => CustomShimmerWidget(height: itemHeight),
  );
}
