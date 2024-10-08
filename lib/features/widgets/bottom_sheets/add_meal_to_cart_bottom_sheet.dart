import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart' as cart_state;
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart' as meal_state;
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_extras_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_sizes_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/order_with_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';
import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_size_model.dart';
import 'package:quiver/strings.dart';

class AddMealToCartBottomSheet extends StatefulWidget {
  const AddMealToCartBottomSheet({super.key, required this.context});

  final BuildContext context;

  @override
  State<AddMealToCartBottomSheet> createState() =>
      _AddMealToCartBottomSheetState();
}

class _AddMealToCartBottomSheetState extends State<AddMealToCartBottomSheet> {
  final ScrollController _scrollController = ScrollController();
  bool _favourite = false;
  MealSizeModel? _selectedSize;
  String? _notes;
  num _quantity = 1;
  final List<ExtraModel> _selectedExtras = [];
  final List<AddMealToCartParams> _selectedOrderTogetherMeals = [];

  _submit() async {
    CartCubit cubit = CartCubit.get(context);
    final MealCubit mealCubit = MealCubit.get(context);

    List<AddMealToCartParams> extrasData = [];

    for (final extra in _selectedExtras) {
      extrasData.add(AddMealToCartParams(id: extra.id, quantity: _quantity));
    }

    cubit.addToCart(
      branchId: mealCubit.meal.branchId!,
      mealId: mealCubit.meal.id!,
      quantity: _quantity,
      notes: _notes,
      sizeId: _selectedSize?.id,
      extras: extrasData,
      orderTogethers: _selectedOrderTogetherMeals,
    );
  }

  @override
  void initState() {
    super.initState();
    final MealCubit cubit = MealCubit.get(context);
    _favourite = cubit.meal.favourite ?? false;
    _getData();
  }

  _getData() async {
    MealCubit cubit = MealCubit.get(context);

    Future.wait({
      cubit.getOrderTogetherMeals(),
      cubit.getMealDetails(),
    });
  }

  _calculatePrice() {
    final MealCubit cubit = MealCubit.get(context);
    final totalPrice = _quantity *
        ((_selectedSize?.offerPrice == null || _selectedSize?.offerPrice == 0
                ? _selectedSize?.price
                : _selectedSize?.offerPrice) ??
            (cubit.meal.offerPrice == null || cubit.meal.offerPrice == 0
                ? (cubit.meal.price ?? 0)
                : (cubit.meal.offerPrice ?? 0)));
    num extrasPrice = 0;
    for (final selectedExtra in _selectedExtras) {
      extrasPrice += selectedExtra.price ?? 0;
    }

    num togetherPrice = 0;
    for (final selectedTogether in _selectedOrderTogetherMeals) {
      togetherPrice +=
          (selectedTogether.price ?? 0) * (selectedTogether.quantity ?? 1);
    }

    return totalPrice + (_quantity * extrasPrice) + togetherPrice;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MealCubit, meal_state.MealsStates>(
      listener: (context, mealState) {
        if (mealState is meal_state.GetMealDetailsErrorState) {
          showCustomSnackBar(mealState.error, context,
              isError: true, isToast: true);
          if (mealState.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        } else if (mealState is meal_state.GetMealDetailsSuccessState) {
          final MealCubit cubit = MealCubit.get(context);
          _favourite = cubit.meal.favourite ?? false;
          _selectedSize = cubit.meal.sizes?.firstOrNull;
        }
        if (mealState is meal_state.GetMealsErrorState) {
          showCustomSnackBar(mealState.error, context,
              isError: true, isToast: true);
          if (mealState.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
        if (mealState is meal_state.AddFavMealErrorState) {
          showCustomSnackBar(mealState.error, context);
          _favourite = !_favourite;
          setState(() {});
          if (mealState.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
      },
      builder: (context, mealState) {
        return BlocConsumer<CartCubit, cart_state.CartStates>(
          listener: (context, cartState) async {
            if (cartState is cart_state.AddToCartErrorState) {
              showCustomSnackBar(cartState.error, context,
                  isError: true, isToast: true);
              if (cartState.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            } else if (cartState is cart_state.AddToCartSuccessState) {
              CartCubit cubit = CartCubit.get(context);
              cubit.getCartCounts();
            }
            if (cartState is cart_state.GetCartCountsErrorState) {
              showCustomSnackBar(cartState.error, context,
                  isError: true, isToast: true);
            } else if (cartState is cart_state.GetCartCountsSuccessState) {
              Navigator.pop(context);
            }
          },
          builder: (context, cartState) {
            final MealCubit cubit = MealCubit.get(context);
            return SizedBox(
              height: MediaQuery.of(context).size.height * 5 / 6,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    controller: _scrollController,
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
                                        imageUrl: cubit.meal.imagePath ?? '',
                                        height: 80.h,
                                        width: 80.w,
                                        fit: BoxFit.cover,
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            image: DecorationImage(
                                              image: imageProvider,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        progressIndicatorBuilder: (context, url,
                                                downloadProgress) =>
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
                                            cubit.meal.name ?? '',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w700),
                                          ),
                                          6.ph,
                                          Row(
                                            children: [
                                              Text(
                                                '${_selectedSize?.price ?? cubit.meal.price} ${tr('rs')}',
                                                style: ((cubit.meal.offerPrice ?? 0) > 0 &&
                                                            _selectedSize ==
                                                                null) ||
                                                        ((_selectedSize?.offerPrice ?? 0) > 0 &&
                                                            _selectedSize !=
                                                                null)
                                                    ? Theme.of(context)
                                                        .textTheme
                                                        .displayMedium
                                                        ?.copyWith(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_SMALL,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            decoration:
                                                                TextDecoration
                                                                    .lineThrough)
                                                    : Theme.of(context)
                                                        .textTheme
                                                        .displayMedium
                                                        ?.copyWith(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_SMALL,
                                                            fontWeight:
                                                                FontWeight.w700),
                                              ),
                                              if (((cubit.meal.offerPrice ??
                                                              0) >
                                                          0 &&
                                                      _selectedSize == null) ||
                                                  ((_selectedSize?.offerPrice ??
                                                              0) >
                                                          0 &&
                                                      _selectedSize !=
                                                          null)) ...{
                                                4.pw,
                                                Text(
                                                  '${_selectedSize?.offerPrice ?? cubit.meal.offerPrice} ${tr('rs')}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelMedium
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_SMALL,
                                                          fontWeight:
                                                              FontWeight.w700),
                                                ),
                                              },
                                            ],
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
                                                icon: SvgPicture.asset(
                                                    'add'.toSvg),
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
                                                icon: SvgPicture.asset(
                                                  'minus'.toSvg,
                                                  color: _quantity == 1
                                                      ? null
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .secondary,
                                                ),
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
                                        cubit.addFavMeal();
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
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                key: const ValueKey('icon2'),
                                                fit: BoxFit.cover,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            mealState is meal_state
                                        .GetMealDetailsLoadingState ||
                                    mealState is meal_state.GetMealsLoadingState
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
                                            if (isNotBlank(
                                                cubit.meal.note)) ...{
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
                                                cubit.meal.note ?? '',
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
                                            if (cubit.meal.sizes?.isNotEmpty ??
                                                false) ...{
                                              MealSizesWidget(
                                                title: tr('size'),
                                                onSelect: (id) {
                                                  if (_selectedSize?.id == id) {
                                                    return;
                                                  }
                                                  _selectedSize = cubit
                                                      .meal.sizes
                                                      ?.firstWhere((size) =>
                                                          size.id == id);
                                                  setState(() {});
                                                },
                                                sizes: cubit.meal.sizes ?? [],
                                                selectedSize: _selectedSize,
                                              ),
                                              24.ph,
                                            },
                                            if (cubit.meal.extras?.isNotEmpty ??
                                                false) ...{
                                              MealExtrasWidget(
                                                title: tr('extra_options'),
                                                onSelect: (id) {
                                                  final extra = cubit
                                                      .meal.extras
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
                                                extras: cubit.meal.extras ?? [],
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
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 8),
                                                  children: cubit
                                                          .orderTogetherMeals
                                                          ?.map((meal) =>
                                                              OrderTogetherCard(
                                                                id: meal.id!,
                                                                imagePath:
                                                                    meal.imagePath ??
                                                                        '',
                                                                price:
                                                                    meal.price ??
                                                                        0,
                                                                title:
                                                                    meal.name ??
                                                                        '',
                                                                onSelected:
                                                                    (togetherMeal) {
                                                                  if (_selectedOrderTogetherMeals
                                                                      .contains(
                                                                          togetherMeal)) {
                                                                    _selectedOrderTogetherMeals.removeWhere((e) =>
                                                                        e.id ==
                                                                        togetherMeal
                                                                            .id);
                                                                    _selectedOrderTogetherMeals
                                                                        .add(
                                                                            togetherMeal);
                                                                  } else {
                                                                    _selectedOrderTogetherMeals
                                                                        .add(
                                                                            togetherMeal);
                                                                  }
                                                                  setState(
                                                                      () {});
                                                                },
                                                              ))
                                                          .toList() ??
                                                      [],
                                                ),
                                              ),
                                              24.ph,
                                            },
                                            InputFormField(
                                              above: true,
                                              maxLines: 3,
                                              labelText: tr('notes'),
                                              hintText: tr('add_notes'),
                                              onTap: () async {
                                                await _scrollController
                                                    .animateTo(
                                                  _scrollController.position
                                                          .maxScrollExtent +
                                                      38,
                                                  duration: const Duration(
                                                      milliseconds: 500),
                                                  curve: Curves.linear,
                                                );
                                                _scrollController.animateTo(
                                                  _scrollController.position
                                                          .maxScrollExtent +
                                                      38,
                                                  duration: const Duration(
                                                      milliseconds: 100),
                                                  curve: Curves.linear,
                                                );
                                              },
                                              onChanged: (notes) =>
                                                  _notes = notes,
                                            ),
                                            24.ph,
                                          ],
                                        ),
                                      ),
                                      Container(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surface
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
                                                      .labelLarge
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_DEFAULT,
                                                          fontWeight:
                                                              FontWeight.w700),
                                                ),
                                              ],
                                            ),
                                            40.ph,
                                            cartState is cart_state
                                                    .AddToCartLoadingState
                                                ? Center(
                                                    child: Platform.isAndroid
                                                        ? const CircularProgressIndicator()
                                                        : const CupertinoActivityIndicator(),
                                                  )
                                                : CustomButton(
                                                    onTap: _submit,
                                                    title: tr('add_cart'),
                                                    assetPath:
                                                        'add_to_cart'.toSvg,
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
      },
    );
  }
}
