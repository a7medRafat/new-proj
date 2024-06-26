import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/features/widgets/cards/language/language_card.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class ChangeLanguageBottomSheet extends StatefulWidget {
  const ChangeLanguageBottomSheet({super.key});

  @override
  State<ChangeLanguageBottomSheet> createState() =>
      _ChangeLanguageBottomSheetState();
}

class _ChangeLanguageBottomSheetState extends State<ChangeLanguageBottomSheet> {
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
                  onTap: () async {
                    if (context.locale.languageCode == 'ar') {
                      Navigator.pop(context);
                      return;
                    }
                    AppConstants.LANGUAGE = 'ar';
                    await context.setLocale(const Locale('ar'));
                    if (!mounted) return;
                    final AuthCubit cubit = AuthCubit.get(context);
                    cubit.updateProfile(lang: context.locale.languageCode);
                    Navigator.pop(context);
                  },
                  selected: context.locale.languageCode == 'ar',
                  title: 'العربية',
                  assetPath: 'arabic',
                ),
                LanguageCard(
                  onTap: () async {
                    if (context.locale.languageCode == 'en') {
                      Navigator.pop(context);
                      return;
                    }
                    AppConstants.LANGUAGE = 'en';
                    await context.setLocale(const Locale('en'));
                    if (!mounted) return;
                    final AuthCubit cubit = AuthCubit.get(context);
                    cubit.updateProfile(lang: context.locale.languageCode);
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
