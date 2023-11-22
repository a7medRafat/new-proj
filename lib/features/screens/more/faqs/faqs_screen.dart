import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/features/widgets/cards/faq/faq_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqsScreenState extends State<FaqsScreen> {
  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    final GeneralCubit generalCubit = GeneralCubit.get(context);
    generalCubit.getFaqs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('faqs'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: BlocConsumer<GeneralCubit, GeneralStates>(
        listener: (context, state) {
          if (state is GetFaqErrorState) {
            showCustomSnackBar(state.error, context, isError: true);
          }
        },
        builder: (context, state) {
          final GeneralCubit cubit = GeneralCubit.get(context);
          if (state is GetFaqLoadingState) {
            return Center(
              child: Platform.isAndroid
                  ? const CircularProgressIndicator()
                  : const CupertinoActivityIndicator(),
            );
          }
          if (cubit.faqs?.isEmpty ?? true) {
            return Center(
              child: Text(
                tr('no_data'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700),
              ),
            );
          }
          return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              itemCount: cubit.faqs?.length,
              itemBuilder: (BuildContext context, int index) => FaqCard(
                    opened: index == 0,
                    faq: cubit.faqs![index],
                  )
              // children:
              //     cubit.faqs?.map((faq) => FaqCard(opened: true)).toList() ?? [],
              // children: const [
              //   FaqCard(opened: true),
              //   FaqCard(),
              //   FaqCard(),
              //   FaqCard(),
              //   FaqCard(),
              // ],
              );
        },
      ),
    );
  }
}
