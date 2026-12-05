import 'package:homeplus_express/theme/brand_colors.dart';
import 'package:homeplus_express/util/material.dart';

ThemeData lightTheme({Color seed = defaultBrandColor}) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: seed),
);
