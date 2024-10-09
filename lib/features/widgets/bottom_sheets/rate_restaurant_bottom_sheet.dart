import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class RateRestaurantBottomSheet extends StatefulWidget {
  const RateRestaurantBottomSheet({super.key});

  @override
  State<RateRestaurantBottomSheet> createState() =>
      _RateRestaurantBottomSheetState();
}

class _RateRestaurantBottomSheetState extends State<RateRestaurantBottomSheet> {
  double _rating = 3;
  String? _notes;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchCubit, BranchesStates>(
      listener: (context, state) {
        if (state is RateBranchErrorState) {
          showCustomSnackBar(state.error, context, isToast: true);
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
        if (state is RateBranchSuccessState) {
          final cubit = OrdersCubit.get(context);
          cubit.getOrders();
          Navigator.pop(context, true);
          showCustomSnackBar(state.message, context,
              isError: false, isToast: true);
        }
      },
      builder: (context, state) {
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Close(),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    4.ph,
                    // Text(
                    //   tr('rate_store'),
                    //   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    //       fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                    //       fontWeight: FontWeight.w700),
                    // ),
                    18.ph,
                    // RatingBar(
                    //   initialRating: 3,
                    //   direction: Axis.horizontal,
                    //   allowHalfRating: true,
                    //   itemSize: 26,
                    //   itemCount: 5,
                    //   ratingWidget: RatingWidget(
                    //     full: SvgPicture.asset(
                    //       'star_filled'.toSvg,
                    //       color: Theme.of(context).colorScheme.secondary,
                    //     ),
                    //     half: SvgPicture.asset(
                    //       'star_half'.toSvg,
                    //       color: Theme.of(context).colorScheme.secondary,
                    //     ),
                    //     empty: SvgPicture.asset(
                    //       'star'.toSvg,
                    //       color: Theme.of(context).colorScheme.secondary,
                    //     ),
                    //   ),
                    //   itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                    //   onRatingUpdate: (rating) {
                    //     _rating = rating;
                    //     setState(() {});
                    //   },
                    // ),
                    // 26.ph,
                    InputFormField(
                      above: true,
                      // readOnly: _isLoading,
                      maxLines: 3,
                      labelText: tr('notes'),
                      hintText: tr('add_notes'),
                      onChanged: (notes) => _notes = notes,
                    ),
                    34.ph,
                  ],
                ),
              ),
              state is RateBranchLoadingState
                  ? Center(
                      child: Platform.isAndroid
                          ? const CircularProgressIndicator()
                          : const CupertinoActivityIndicator(),
                    )
                  : Row(
                      children: [
                        20.pw,
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              final BranchCubit branchCubit =
                                  BranchCubit.get(context);

                              branchCubit.rateBranch(
                                  body: _notes, rate: _rating);
                            },
                            title: tr('rating'),
                          ),
                        ),
                        12.pw,
                        Expanded(
                          child: CustomButton(
                            onTap: () => Navigator.pop(context),
                            title: tr('not_now'),
                            color: Theme.of(context).scaffoldBackgroundColor,
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_LARGE,
                                    fontWeight: FontWeight.w700),
                          ),
                        ),
                        20.pw,
                      ],
                    ),
              38.ph,
              MediaQuery.of(context).viewInsets.bottom.ph,
            ],
          ),
        );
      },
    );
  }
}
