import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/language/language_card.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class ChangeLanguageBottomSheet extends StatelessWidget {
  const ChangeLanguageBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        color: Theme.of(context).cardColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Close(),
                ],
              ),
              Text(
                tr('app_language'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
          20.ph,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                LanguageCard(
                  onTap: () {
                    if (context.locale.languageCode == 'ar') {
                      Navigator.pop(context);
                      return;
                    }
                    AppConstants.LANGUAGE = 'ar';
                    context.setLocale(const Locale('ar'));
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
                      return;
                    }
                    AppConstants.LANGUAGE = 'en';
                    context.setLocale(const Locale('en'));
                    Navigator.pop(context);
                  },
                  selected: context.locale.languageCode == 'en',
                  title: 'English',
                  assetPath: 'english',
                ),
              ],
            ),
          ),
          40.ph,
        ],
      ),
    );
  }
}
