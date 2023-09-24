import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/language/language_card.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class ChangeLanguagePopUp extends StatelessWidget {
  const ChangeLanguagePopUp({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      contentPadding: const EdgeInsets.all(20),
      titlePadding: EdgeInsets.only(
          right: context.locale.languageCode == 'ar' ? 20 : 0,
          left: context.locale.languageCode == 'en' ? 20 : 0),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            tr('app_language'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const Close(),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LanguageCard(
            onTap: () {
              if (context.locale.languageCode == 'ar') {
                Navigator.pop(context);
                Navigator.pop(context);
                return;
              }
              context.setLocale(const Locale('ar'));
              Navigator.pop(context);
              Navigator.pop(context);
            },
            selected: context.locale.languageCode == 'ar',
            title: 'العربية',
            assetPath: 'arabic',
          ),
          LanguageCard(
            onTap: () {
              if (context.locale.languageCode == 'en') {
                Navigator.pop(context);
                Navigator.pop(context);
                return;
              }
              context.setLocale(const Locale('en'));
              Navigator.pop(context);
              Navigator.pop(context);
            },
            selected: context.locale.languageCode == 'en',
            title: 'English',
            assetPath: 'english',
          ),
        ],
      ),
    );
  }
}
