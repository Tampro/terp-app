import 'package:get/get.dart';
import 'package:homeplus_express/features/language/controllers/language_controller.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/material.dart';

class LanguageSwitchWidget extends StatelessWidget {
  const LanguageSwitchWidget({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<LanguageController>(
    builder: (controller) => SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        for (final language in AppConstants.languages)
          ButtonSegment(value: language.code, label: Text(language.name)),
      ],
      selected: {controller.languageCode},
      onSelectionChanged: (selection) =>
          controller.setLanguage(selection.first),
    ),
  );
}
