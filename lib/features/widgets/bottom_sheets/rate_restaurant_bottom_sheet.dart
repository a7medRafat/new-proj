import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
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
          showCustomSnackBar(state.message, context, isToast: true);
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
                    const SizedBox(height: 4),
                    Text(
                      tr('rate_store'),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 18),
                    RatingBar(
                      initialRating: 3,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemSize: 26,
                      itemCount: 5,
                      ratingWidget: RatingWidget(
                        full: SvgPicture.asset(
                          'star_filled'.toSvg,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        half: SvgPicture.asset(
                          'star_half'.toSvg,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        empty: SvgPicture.asset(
                          'star'.toSvg,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                      onRatingUpdate: (rating) {
                        _rating = rating;
                        setState(() {});
                      },
                    ),
                    const SizedBox(
                      height: 26,
                    ),
                    InputFormField(
                      above: true,
                      // readOnly: _isLoading,
                      maxLines: 3,
                      labelText: tr('notes'),
                      hintText: tr('add_notes'),
                      onChanged: (notes) => _notes = notes,
                    ),
                    const SizedBox(height: 34),
                  ],
                ),
              ),
              state is RateBranchLoadingState
                  ? AppProgressBar()
                  : Row(
                      children: [
                        const SizedBox(width: 20),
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            onTap: () => Navigator.of(context).pop(),
                            title: tr('not_now'),
                            color: ColorsManager.scaffoldBackgroundColor,
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_LARGE,
                                    fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
              const SizedBox(height: 38),
              SizedBox(height: MediaQuery.viewInsetsOf(context).bottom),
            ],
          ),
        );
      },
    );
  }
}
