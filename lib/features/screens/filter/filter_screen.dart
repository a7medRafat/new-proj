import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurants_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/filter/filter_type_selector.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key, this.fromBranches = false});

  final bool fromBranches;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final List<int> _types = [];
  double? _rating;
  double? _distanceValue;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    final GeneralCubit cubit = GeneralCubit.get(context);

    cubit.getCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('filter'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: BlocConsumer<GeneralCubit, GeneralStates>(
        listener: (context, state) {
          if (state is GetCategoriesErrorState) {
            showCustomSnackBar(state.error, context, isError: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
        },
        builder: (context, state) {
          final GeneralCubit cubit = GeneralCubit.get(context);
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            state is GetCategoriesLoadingState
                                ? Center(
                                    child: Platform.isAndroid
                                        ? const CircularProgressIndicator()
                                        : const CupertinoActivityIndicator(),
                                  )
                                : cubit.categories?.isEmpty ?? true
                                    ? const SizedBox()
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr('type'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_LARGE,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          12.ph,
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: cubit.categories
                                                    ?.map(
                                                      (category) =>
                                                          FilterTypeSelector(
                                                        onTap: () {
                                                          if (_types.contains(
                                                              category.id)) {
                                                            _types.removeWhere(
                                                                (categoryId) =>
                                                                    categoryId ==
                                                                    category
                                                                        .id);
                                                            setState(() {});
                                                            return;
                                                          }
                                                          _types.add(
                                                              category.id!);
                                                          setState(() {});
                                                        },
                                                        selected:
                                                            _types.contains(
                                                                category.id),
                                                        title:
                                                            category.name ?? '',
                                                      ),
                                                    )
                                                    .toList() ??
                                                [],
                                          ),
                                        ],
                                      ),
                            26.ph,
                            // Text(
                            //   tr('rate'),
                            //   style: Theme.of(context)
                            //       .textTheme
                            //       .labelLarge
                            //       ?.copyWith(
                            //           fontSize: Dimensions.FONT_SIZE_LARGE,
                            //           fontWeight: FontWeight.w700),
                            // ),
                            // 12.ph,
                            // Row(
                            //   children: [
                            //     RatingBar(
                            //       initialRating: 0,
                            //       direction: Axis.horizontal,
                            //       allowHalfRating: true,
                            //       itemSize: 20,
                            //       itemCount: 5,
                            //       glow: false,
                            //       ratingWidget: RatingWidget(
                            //         full: SvgPicture.asset(
                            //           'star_filled'.toSvg,
                            //           color: Theme.of(context)
                            //               .colorScheme
                            //               .secondary,
                            //         ),
                            //         half: SvgPicture.asset(
                            //           'star_half'.toSvg,
                            //           color: Theme.of(context)
                            //               .colorScheme
                            //               .secondary,
                            //         ),
                            //         empty: SvgPicture.asset(
                            //           'star'.toSvg,
                            //           color: Theme.of(context)
                            //               .colorScheme
                            //               .secondary,
                            //         ),
                            //       ),
                            //       itemPadding:
                            //           const EdgeInsets.symmetric(horizontal: 5),
                            //       onRatingUpdate: (rating) {
                            //         _rating = rating;
                            //         setState(() {});
                            //       },
                            //     ),
                            //     10.pw,
                            //     Text(
                            //       '${_rating ?? 0} ${tr('stars')}',
                            //       style: Theme.of(context)
                            //           .textTheme
                            //           .labelLarge
                            //           ?.copyWith(
                            //               fontSize:
                            //                   Dimensions.FONT_SIZE_DEFAULT,
                            //               fontWeight: FontWeight.w400),
                            //     ),
                            //   ],
                            // ),
                            // 26.ph,
                            Text(
                              tr('distance'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700),
                            ),
                            12.ph,
                            Slider(
                              value: _distanceValue ?? 0.0,
                              onChanged: (value) {
                                _distanceValue = value;
                                setState(() {});
                              },
                              min: 0,
                              max: 10,
                              divisions: 10,
                              label: '${_distanceValue ?? 0} ${tr('km')}',
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '0 ${tr('km')}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${_distanceValue ?? 0} ${tr('km')}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        color: Theme.of(context).cardColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                onTap: () {
                                  final branchCubit =
                                      BranchesCubit.get(context);
                                  final locationCubit =
                                      LocationCubit.get(context);

                                  branchCubit.getAllBranches(
                                      isFilter: true,
                                      location: locationCubit.selectedLocation,
                                      radius: _distanceValue,
                                      rates: _rating,
                                      categories: _types);

                                  Navigator.pop(context);

                                  if (!widget.fromBranches) {
                                    Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (_) =>
                                                const RestaurantsScreen(
                                                    fromFilter: true)));
                                  } else {
                                    Navigator.pushReplacement(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (_) =>
                                                const RestaurantsScreen(
                                                    fromFilter: true)));
                                  }
                                },
                                title: tr('apply'),
                              ),
                            ),
                            12.pw,
                            Expanded(
                              child: CustomButton(
                                onTap: () => Navigator.pop(context),
                                title: tr('cancel'),
                                color: Theme.of(context).colorScheme.surface,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_LARGE,
                                        fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
