import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_extras_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_sizes_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/order_with_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/meal_size_model.dart';
import 'package:quiver/strings.dart';

class AddMealToCartBottomSheet extends StatefulWidget {
  const AddMealToCartBottomSheet(
      {Key? key, required this.context, required this.meal})
      : super(key: key);

  final BuildContext context;
  final MealModel meal;

  @override
  State<AddMealToCartBottomSheet> createState() =>
      _AddMealToCartBottomSheetState();
}

class _AddMealToCartBottomSheetState extends State<AddMealToCartBottomSheet> {
  bool _isLoading = false;
  bool _favourite = false;
  MealSizeModel? _selectedSize;
  String? _notes;
  num _quantity = 1;
  final List<ExtraModel> _selectedExtras = [];

  _submit() async {
    try {
      _isLoading = true;
      setState(() {});
      Navigator.pop(context, true);
      // final snackBar = SnackBar(
      //   content: Text(
      //     tr('added_to_cart'),
      //     style: Theme.of(context).textTheme.displaySmall?.copyWith(
      //         fontSize: Dimensions.FONT_SIZE_LARGE,
      //         fontWeight: FontWeight.w400),
      //   ),
      //   backgroundColor: Theme.of(context).colorScheme.secondary,
      //   behavior: SnackBarBehavior.floating,
      //   shape: const StadiumBorder(),
      //   action: SnackBarAction(
      //     onPressed: () => Navigator.push(widget.context,
      //         CupertinoPageRoute(builder: (_) => const CartScreen())),
      //     label: tr('show_cart'),
      //     textColor: Theme.of(context).cardColor,
      //   ),
      //   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
      // );
      // ScaffoldMessenger.of(context).showSnackBar(snackBar);
      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      setState(() {});
      // showCustomSnackBar(readableError(e), context, isError: true);
    }
  }

  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    MealsCubit cubit = MealsCubit.get(context);

    await Future.wait({
      cubit.getMeals(widget.meal.branchId!, widget.meal.mealCategoryId!, 1),
      cubit.getMealDetails(widget.meal.id!),
    });
    _selectedSize = cubit.meal?.sizes?.first;
    setState(() {});
  }

  _calculatePrice() {
    final totalPrice = _quantity *
        (_selectedSize?.price ??
            (widget.meal.offerPrice ?? widget.meal.price ?? 0));
    num extrasPrice = 0;
    for (final selectedExtra in _selectedExtras) {
      extrasPrice += selectedExtra.price ?? 0;
    }

    return totalPrice + (_quantity * extrasPrice);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MealsCubit, MealsStates>(
      listener: (context, state) {
        if (state is GetMealDetailsErrorState) {
          showCustomSnackBar(state.error, context, isError: true);
        }
        if (state is GetMealsErrorState) {
          showCustomSnackBar(state.error, context, isError: true);
        }
      },
      builder: (context, state) {
        MealsCubit cubit = MealsCubit.get(context);
        return SizedBox(
          height: MediaQuery.of(context).size.height * 5 / 6,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      color: Theme.of(context).cardColor,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: widget.meal.imagePath ?? '',
                                    height: 80.h,
                                    width: 80.w,
                                    fit: BoxFit.cover,
                                    imageBuilder: (context, imageProvider) =>
                                        Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    progressIndicatorBuilder:
                                        (context, url, downloadProgress) =>
                                            const CupertinoActivityIndicator(),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                  ),
                                  12.pw,
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.meal.name ?? '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                                fontSize: Dimensions
                                                    .FONT_SIZE_DEFAULT,
                                                fontWeight: FontWeight.w700),
                                      ),
                                      6.ph,
                                      // Row(
                                      //   children: [
                                      //     RatingBar(
                                      //       initialRating: 4,
                                      //       direction: Axis.horizontal,
                                      //       allowHalfRating: true,
                                      //       itemSize: 10,
                                      //       itemCount: 5,
                                      //       ratingWidget: RatingWidget(
                                      //         full: SvgPicture.asset('star_filled'.toSvg),
                                      //         half: SvgPicture.asset('star_half'.toSvg),
                                      //         empty: SvgPicture.asset('star'.toSvg),
                                      //       ),
                                      //       ignoreGestures: true,
                                      //       itemPadding:
                                      //           const EdgeInsets.symmetric(horizontal: 1),
                                      //       onRatingUpdate: (rating) {},
                                      //     ),
                                      //     4.pw,
                                      //     Text(
                                      //       '(118)',
                                      //       style: Theme.of(context)
                                      //           .textTheme
                                      //           .displayMedium
                                      //           ?.copyWith(
                                      //               fontSize:
                                      //                   Dimensions.FONT_SIZE_EXTRA_SMALL,
                                      //               fontWeight: FontWeight.w400),
                                      //     ),
                                      //   ],
                                      // ),
                                      // 6.ph,
                                      Text(
                                        '${_selectedSize?.price ?? widget.meal.price} ${tr('rs')}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                fontSize:
                                                    Dimensions.FONT_SIZE_SMALL,
                                                fontWeight: FontWeight.w700),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            tr('quantity'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              _quantity++;
                                              setState(() {});
                                            },
                                            icon: SvgPicture.asset('add'.toSvg),
                                          ),
                                          Text(
                                            '$_quantity',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_EXTRA_LARGE,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              if (_quantity == 1) return;
                                              _quantity--;
                                              setState(() {});
                                            },
                                            icon:
                                                SvgPicture.asset('minus'.toSvg),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                const Close(),
                                IconButton(
                                  onPressed: () {
                                    _favourite = !_favourite;
                                    setState(() {});
                                  },
                                  icon: CustomAnimatedSwitcher(
                                    asset: _favourite
                                        ? SvgPicture.asset(
                                            'favourite_filled'.toSvg,
                                            height: 16,
                                            width: 16,
                                            key: const ValueKey('icon1'),
                                            fit: BoxFit.cover,
                                          )
                                        : SvgPicture.asset(
                                            'favourite'.toSvg,
                                            height: 16,
                                            width: 16,
                                            color:
                                                Theme.of(context).primaryColor,
                                            key: const ValueKey('icon2'),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        state is GetMealDetailsLoadingState ||
                                state is GetMealsLoadingState
                            ? Center(
                                child: Platform.isAndroid
                                    ? const CircularProgressIndicator()
                                    : const CupertinoActivityIndicator(),
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // 24.ph,
                                        if (isNotBlank(widget.meal.note)) ...{
                                          Text(
                                            tr('desc'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          8.ph,
                                          Text(
                                            widget.meal.note ?? '',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_SMALL,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          30.ph,
                                        },
                                        if (cubit.meal?.sizes?.isNotEmpty ??
                                            false) ...{
                                          MealSizesWidget(
                                            title: tr('size'),
                                            onSelect: (id) {
                                              if (_selectedSize?.id == id) {
                                                return;
                                              }
                                              _selectedSize = cubit.meal?.sizes
                                                  ?.firstWhere(
                                                      (size) => size.id == id);
                                              setState(() {});
                                            },
                                            sizes: cubit.meal?.sizes ?? [],
                                            selectedSize: _selectedSize,
                                          ),
                                          24.ph,
                                        },
                                        if (cubit.meal?.extras?.isNotEmpty ??
                                            false) ...{
                                          MealExtrasWidget(
                                            title: tr('extra_options'),
                                            onSelect: (id) {
                                              final extra = cubit.meal?.extras
                                                  ?.firstWhere((extra) =>
                                                      extra.id == id);
                                              if (_selectedExtras
                                                  .contains(extra)) {
                                                _selectedExtras.removeWhere(
                                                    (e) => e == extra);
                                              } else if (_selectedExtras
                                                      .length ==
                                                  2) {
                                                _selectedExtras.removeAt(0);
                                                _selectedExtras.add(extra!);
                                              } else {
                                                _selectedExtras.add(extra!);
                                              }
                                              setState(() {});
                                            },
                                            selectedExtras: _selectedExtras,
                                            extras: cubit.meal?.extras ?? [],
                                          ),
                                          24.ph,
                                        },
                                        if (cubit.orderTogetherMeals
                                                ?.isNotEmpty ??
                                            false) ...{
                                          Text(
                                            tr('order_together'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          2.ph,
                                          SizedBox(
                                            height: 220,
                                            child: ListView(
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              scrollDirection: Axis.horizontal,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8),
                                              children: cubit.orderTogetherMeals
                                                      ?.map((meal) =>
                                                          OrderTogetherCard(
                                                            imagePath:
                                                                meal.imagePath ??
                                                                    '',
                                                            price:
                                                                meal.price ?? 0,
                                                            title:
                                                                meal.name ?? '',
                                                          ))
                                                      .toList() ??
                                                  [],
                                              // children: [
                                              //   OrderTogetherCard(
                                              //     imagePath: 'mayo'.toImage,
                                              //     price: 1,
                                              //     title: 'مايونيز',
                                              //   ),
                                              //   OrderTogetherCard(
                                              //     imagePath: 'katchup'.toImage,
                                              //     price: 1,
                                              //     title: 'كاتشب',
                                              //   ),
                                              //   OrderTogetherCard(
                                              //     imagePath: 'mayo'.toImage,
                                              //     price: 1,
                                              //     title: 'مايونيز',
                                              //   ),
                                              //   OrderTogetherCard(
                                              //     imagePath: 'katchup'.toImage,
                                              //     price: 1,
                                              //     title: 'كاتشب',
                                              //   ),
                                              // ],
                                            ),
                                          ),
                                          24.ph,
                                        },
                                        InputFormField(
                                          above: true,
                                          readOnly: _isLoading,
                                          maxLines: 3,
                                          labelText: tr('notes'),
                                          hintText: tr('add_notes'),
                                          onChanged: (notes) => _notes = notes,
                                        ),
                                        24.ph,
                                      ],
                                    ),
                                  ),
                                  Container(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .background
                                        .withOpacity(0.3),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Column(
                                      children: [
                                        24.ph,
                                        Row(
                                          children: [
                                            Text(
                                              '${tr('total_price')}: ',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                      fontSize: Dimensions
                                                          .FONT_SIZE_DEFAULT,
                                                      fontWeight:
                                                          FontWeight.w700),
                                            ),
                                            Text(
                                              '${_calculatePrice()} ${tr('rs')}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                      fontSize: Dimensions
                                                          .FONT_SIZE_DEFAULT,
                                                      fontWeight:
                                                          FontWeight.w700),
                                            ),
                                          ],
                                        ),
                                        40.ph,
                                        !_isLoading
                                            ? CustomButton(
                                                onTap: _submit,
                                                title: tr('add_cart'),
                                                assetPath: 'add_to_cart'.toSvg,
                                              )
                                            : Center(
                                                child: Platform.isAndroid
                                                    ? const CircularProgressIndicator()
                                                    : const CupertinoActivityIndicator(),
                                              ),
                                        38.ph,
                                        MediaQuery.of(context)
                                            .viewInsets
                                            .bottom
                                            .ph,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
