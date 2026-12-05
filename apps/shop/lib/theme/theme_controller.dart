import 'package:get/get.dart';
import 'package:homeplus_express/theme/brand_colors.dart';
import 'package:homeplus_express/util/material.dart';

/// Brand seed colour from `/v1/settings/public`; the app rebuilds its themes when it changes.
class ThemeController extends GetxController {
  Color seed = defaultBrandColor;

  void applyBrand(String? themeColor) {
    final color = brandColor(themeColor);
    if (color == null || color == seed) return;
    seed = color;
    update();
  }
}
