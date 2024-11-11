import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:quiver/strings.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  @override
  void initState() {
    super.initState();
    GeneralCubit.get(context).getSettings();
  }

  String htmlToString(String htmlContent) {
    // Regex to remove HTML tags
    return htmlContent.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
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
          body: BlocConsumer<GeneralCubit, GeneralStates>(
            listener: (context, state) {
              if (state is GetSettingsErrorState) {
                showCustomSnackBar(state.error, context, isError: true);
                Navigator.pop(context);
              }
            },
            builder: (context, state) {
              if (state is GetSettingsLoadingState) {
                return Center(
                  child: AppProgressBar(),
                );
              } else if (state is GetSettingsSuccessState) {
                final termsText = context.locale.languageCode == 'ar'
                    ? state.settings?.termsAr ?? ''
                    : state.settings?.termsEn ?? '';
                return isBlank(termsText)
                    ? Center(
                        child: Text(
                          tr('no_data'),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                      )
                    : SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  htmlToString(termsText),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium!
                                      .copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
              } else {
                return SizedBox.shrink();
              }
            },
          )),
    );
  }
}
