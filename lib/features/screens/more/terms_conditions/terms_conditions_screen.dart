import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:quiver/strings.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  @override
  Widget build(BuildContext context) {
    final GeneralCubit cubit = GeneralCubit.get(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('terms_conditions'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: isBlank(context.locale.languageCode == 'ar'
              ? cubit.settings?.termsAr ?? ''
              : cubit.settings?.termsEn ?? '')
          ? Center(
              child: Text(
                tr('no_data'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700),
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Row(
                children: [
                  Text(
                    context.locale.languageCode == 'ar'
                        ? cubit.settings?.termsAr ?? ''
                        : cubit.settings?.termsEn ?? '',
                    style: Theme.of(context).textTheme.displayMedium!.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
    );
  }
}
