import 'package:get/get.dart';
import 'package:homeplus_express/features/language/controllers/language_controller.dart';
import 'package:homeplus_express/helper/get_di.dart' as di;
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/theme/dark_theme.dart';
import 'package:homeplus_express/theme/light_theme.dart';
import 'package:homeplus_express/theme/theme_controller.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/messages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final languages = await di.init();
  runApp(MyApp(languages: languages));
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>> languages;
  const MyApp({super.key, required this.languages});

  @override
  Widget build(BuildContext context) => GetBuilder<ThemeController>(
    builder: (theme) => GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: lightTheme(seed: theme.seed),
      darkTheme: darkTheme(seed: theme.seed),
      translations: Messages(languages: languages),
      locale: Get.find<LanguageController>().locale,
      fallbackLocale: const Locale(AppConstants.defaultLanguage),
      initialRoute: RouteHelper.getInitialRoute(),
      getPages: RouteHelper.routes,
      defaultTransition: Transition.cupertino,
    ),
  );
}
