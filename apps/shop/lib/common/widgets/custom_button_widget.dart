import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

class CustomButtonWidget extends StatelessWidget {
  final String buttonText;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;
  final IconData? icon;

  const CustomButtonWidget({
    super.key,
    required this.buttonText,
    this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(buttonText);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(double.infinity, Dimensions.touchTarget),
      ),
    );
    final onTap = isLoading ? null : onPressed;
    if (outlined) {
      return OutlinedButton(onPressed: onTap, style: style, child: child);
    }
    return icon == null || isLoading
        ? FilledButton(onPressed: onTap, style: style, child: child)
        : FilledButton.icon(
            onPressed: onTap,
            style: style,
            icon: Icon(icon),
            label: child,
          );
  }
}
