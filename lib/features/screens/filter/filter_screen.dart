import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurants_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/filter/filter_type_selector.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/models/filter_model.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen(
      {super.key, this.fromBranches = false, required this.location});

  final bool fromBranches;
  final LatLng? location;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final List<int> _types = [];
  double? _rating;
  int _distanceValue = 4;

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
        backgroundColor: ColorsManager.scaffoldBackgroundColor,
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
            showCustomSnackBar(state.message, context, isError: true);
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
                                ? AppProgressBar()
                                : cubit.categories?.isEmpty ?? true
                                    ? const SizedBox.shrink()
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
                                          const SizedBox(height: 12),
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
                            const SizedBox(height: 25)
                            // Text(
                            //   tr('rate'),
                            //   style: Theme.of(context)
                            //       .textTheme
                            //       .labelLarge
                            //       ?.copyWith(
                            //           fontSize: Dimensions.FONT_SIZE_LARGE,
                            //           fontWeight: FontWeight.w700),
                            // ),
                            // const SizedBox(height: 12),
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
                            //     const SizedBox(width: 10),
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
                            ,
                            Text(
                              tr('distance'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 12),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                thumbShape: RoundSliderThumbShape(
                                    enabledThumbRadius: 15.0),
                                overlayShape: RoundSliderOverlayShape(
                                    overlayRadius: 30.0),
                                thumbColor: ColorsManager.secondaryColor,
                                activeTrackColor: ColorsManager.secondaryColor,
                                overlayColor: Color(0x1fEB1555),
                                inactiveTrackColor:
                                    ColorsManager.lightSecondaryColor,
                              ),
                              child: Slider(
                                value: _distanceValue.toDouble(),
                                onChanged: (double value) {
                                  setState(() {
                                    _distanceValue = value.toInt();
                                  });
                                },
                                min: 1,
                                max: 10,
                                divisions: 10,
                                label: '$_distanceValue ${tr('km')}',
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '1 ${tr('km')}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '$_distanceValue ${tr('km')}',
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
                                  // if (!widget.fromBranches) {
                                  //   Navigator.push(
                                  //       context,
                                  //       CupertinoPageRoute(
                                  //           builder: (_) => RestaurantsScreen(
                                  //               filterModel: FilterModel(
                                  //                   rates: _rating,
                                  //                   radius: _rating,
                                  //                   categories: _types),
                                  //               fromFilter: true)));
                                  // } else {
                                  Navigator.pushReplacement(
                                      context,
                                      CupertinoPageRoute(
                                          builder: (_) => RestaurantsScreen(
                                                location: widget.location,
                                                filterModel: FilterModel(
                                                    rates: _rating,
                                                    radius: _distanceValue,
                                                    categories: _types),
                                                fromFilter: true,
                                              )));
                                  // }
                                },
                                title: tr('apply'),
                              ),
                            ),
                            const SizedBox(width: 12),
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
