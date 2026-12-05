import 'package:homeplus_express/util/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 650;

  static bool isTab(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 650 && width < 1300;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1300;
}
