import 'package:homeplus_express/util/material.dart';

/// Default brand: the platform blue (web BRAND_COLORS.blue).
const Color defaultBrandColor = Color(0xFF3B82F6);

/// Named brand colours of the web Brand settings (`themeColor`).
const Map<String, Color> brandColors = {
  'blue': Color(0xFF3B82F6),
  'green': Color(0xFF10B981),
  'purple': Color(0xFF8B5CF6),
  'orange': Color(0xFFF97316),
  'red': Color(0xFFEF4444),
  'teal': Color(0xFF14B8A6),
};

/// `themeColor` is a preset name or #rrggbb; anything else = null (keep the default).
Color? brandColor(String? value) {
  if (value == null) return null;
  final hex = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value);
  if (hex != null) return Color(int.parse('FF${hex.group(1)}', radix: 16));
  return brandColors[value];
}
