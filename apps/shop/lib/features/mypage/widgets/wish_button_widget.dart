import 'package:get/get.dart';
import 'package:homeplus_express/features/mypage/controllers/wishlist_controller.dart';
import 'package:homeplus_express/util/material.dart';

/// Heart toggle of one item (찜). Guests are asked to log in / join on tap. [filled] draws a round background, for use
/// on top of an image.
class WishButtonWidget extends StatelessWidget {
  final String itemId;
  final bool filled;
  const WishButtonWidget({
    super.key,
    required this.itemId,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => GetBuilder<WishlistController>(
    builder: (c) {
      final scheme = Theme.of(context).colorScheme;
      final wished = c.isWished(itemId);
      final button = IconButton(
        tooltip: (wished ? 'wish_remove' : 'wish_add').tr,
        isSelected: wished,
        onPressed: c.busyItems.contains(itemId) ? null : () => c.toggle(itemId),
        icon: Icon(
          wished ? Icons.favorite : Icons.favorite_border,
          color: wished ? scheme.error : scheme.onSurfaceVariant,
        ),
      );
      if (!filled) return button;
      return Material(
        color: scheme.surface.withValues(alpha: 0.85),
        shape: const CircleBorder(),
        child: button,
      );
    },
  );
}
