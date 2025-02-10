import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/favorite_button.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart' as cart_state;
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart' as meal_state;
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_extras_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_sizes_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/order_with_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/confirm_cancel_popup.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';
import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/meal_size_model.dart';
import 'package:quiver/strings.dart';

class AddMealToCartBottomSheet extends StatefulWidget {
  const AddMealToCartBottomSheet(
      {super.key,
      required this.meal,
      required this.onUpdate,
      required this.fromCart});
  final MealModel? meal;
  final Function(num) onUpdate;
  final bool fromCart;

  @override
  State<AddMealToCartBottomSheet> createState() =>
      _AddMealToCartBottomSheetState();
}

class _AddMealToCartBottomSheetState extends State<AddMealToCartBottomSheet> {
  final ScrollController _scrollController = ScrollController();

  bool _favorite = false;
  MealSizeModel? _selectedSize;
  final TextEditingController _notesController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  num _quantity = 1;
  final List<ExtraModel> _selectedExtras = [];
  final List<AddMealToCartParams> _selectedOrderTogetherMeals = [];
  MealModel? _meal;
  _submit() async {
    if (_formKey.currentState?.validate() == false) {
      return;
    }

    _formKey.currentState?.save();
    CartCubit cubit = CartCubit.get(context);

    List<AddMealToCartParams> extrasData = [];

    for (final extra in _selectedExtras) {
      extrasData.add(AddMealToCartParams(id: extra.id, quantity: _quantity));
    }

    cubit.addToCart(
      branchId: widget.meal?.branchId ?? 0,
      mealId: widget.meal?.id ?? 0,
      quantity: _quantity,
      notes: _notesController.text,
      sizeId: _selectedSize?.id,
      extras: extrasData,
      orderTogethers: _selectedOrderTogetherMeals,
    );
  }

  @override
  void initState() {
    super.initState();
    _favorite = widget.meal?.favorite ?? false;
    _getData();
  }

  _getData() async {
    MealCubit cubit = MealCubit.get(context);
    _meal = widget.meal;
    _favorite = widget.meal?.favorite ?? false;
    _selectedSize = widget.meal?.sizes?.firstOrNull;
    cubit.getOrderTogetherMeals(
      branchId: widget.meal?.branchId ?? 0,
      mealCategoryId: widget.meal?.mealCategoryId ?? 0,
    );
    // Future.wait({

    //   cubit.getMealDetails(mealId: widget.mealId),
    // });
  }

  _calculatePrice(MealModel? meal) {
    final totalPrice = _quantity *
        ((_selectedSize?.offerPrice == null || _selectedSize?.offerPrice == 0
                ? _selectedSize?.price
                : _selectedSize?.offerPrice) ??
            (meal?.offerPrice == null || meal?.offerPrice == 0
                ? (meal?.price ?? 0)
                : (meal?.offerPrice ?? 0)));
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
        if (mealState is meal_state.AddFavMealErrorState) {
          showCustomSnackBar(mealState.message, context);
          _favorite = !_favorite;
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
        return BlocConsumer<CartCubit, cart_state.CartState>(
          listener: (context, cartState) {
            if (cartState.isAddItemError) {
              if (cartState.statusCode == 402) {
                showDialog(
                    context: context,
                    builder: (_) => ConfirmCancelPopUp(
                          title: tr('another_cart_item_warning'),
                          onConfirm: () {
                            CartCubit.get(context).deleteCart();
                            Navigator.pop(context);
                          },
                          onCancel: () {},
                        ));
              } else if (cartState.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              } else {
                showCustomSnackBar(
                    cartState.errorMessage ?? tr('server_error'), context,
                    isError: true, isToast: true);
              }
            } else if (cartState.isAddItemLoaded) {
              if (widget.fromCart == true) {
                widget.onUpdate(_quantity);
              }
              Navigator.pop(context);
            } else if (cartState.isDeleted) {
              _submit();
            }
          },
          builder: (context, cartState) {
            final MealCubit cubit = MealCubit.get(context);
            return SizedBox(
              height: MediaQuery.sizeOf(context).height * 5 / 6,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: SingleChildScrollView(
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl: _meal?.imagePath ?? '',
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
                                            progressIndicatorBuilder: (context,
                                                    url, downloadProgress) =>
                                                const AppProgressBar(),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                          const SizedBox(width: 12),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _meal?.name ?? '',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                        fontSize: Dimensions
                                                            .FONT_SIZE_DEFAULT,
                                                        fontWeight:
                                                            FontWeight.w700),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  if (_selectedSize?.price !=
                                                          null ||
                                                      _meal?.price != null) ...{
                                                    Text(
                                                      '${_selectedSize?.price ?? _meal?.price} ${tr('rs')}',
                                                      style: ((_meal?.offerPrice ?? 0) > 0 &&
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
                                                                      FontWeight
                                                                          .w700,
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
                                                  },
                                                  if (((_meal?.offerPrice ??
                                                                  0) >
                                                              0 &&
                                                          _selectedSize ==
                                                              null) ||
                                                      ((_selectedSize?.offerPrice ??
                                                                  0) >
                                                              0 &&
                                                          _selectedSize !=
                                                              null)) ...{
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '${_selectedSize?.offerPrice ?? _meal?.offerPrice} ${tr('rs')}',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelMedium
                                                          ?.copyWith(
                                                              fontSize: Dimensions
                                                                  .FONT_SIZE_SMALL,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                    ),
                                                  },
                                                ],
                                              ),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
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
                                                                FontWeight
                                                                    .w700),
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
                                                                FontWeight
                                                                    .w700),
                                                  ),
                                                  IconButton(
                                                    onPressed: () {
                                                      if (_quantity == 1)
                                                        return;
                                                      _quantity--;
                                                      setState(() {});
                                                    },
                                                    icon: SvgPicture.asset(
                                                      'minus'.toSvg,
                                                      color: _quantity == 1
                                                          ? null
                                                          : ColorsManager
                                                              .primaryTeal,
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
                                        FavoriteButton(
                                          key: ValueKey(_meal?.id),
                                          isFavorite: _favorite,
                                          onPressed: () {
                                            cubit.addFavMeal(mealId: _meal?.id);
                                            _favorite = !_favorite;
                                            setState(() {});
                                          },
                                          unSelectedColor:
                                              ColorsManager.primaryColor,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                mealState is meal_state
                                            .GetMealDetailsLoadingState ||
                                        mealState
                                            is meal_state.GetMealsLoadingState
                                    ? AppProgressBar()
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
                                                // const SizedBox(height: 24),
                                                if (isNotBlank(
                                                    _meal?.note)) ...{
                                                  Text(
                                                    tr('desc'),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_DEFAULT,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    _meal?.note ?? '',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_SMALL,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w400),
                                                  ),
                                                  const SizedBox(height: 16),
                                                },

                                                Text(
                                                  tr('preparing_time'),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_DEFAULT,
                                                          fontWeight:
                                                              FontWeight.w700),
                                                ),

                                                const SizedBox(height: 8),
                                                Text(
                                                  Utils.getProcessingTimeText(
                                                      _meal?.processingTime,
                                                      context),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_SMALL,
                                                          fontWeight:
                                                              FontWeight.w400),
                                                ),
                                                const SizedBox(height: 16),

                                                if (_meal?.sizes?.isNotEmpty ??
                                                    false) ...{
                                                  MealSizesWidget(
                                                    title: tr('size'),
                                                    onSelect: (id) {
                                                      if (_selectedSize?.id ==
                                                          id) {
                                                        return;
                                                      }
                                                      _selectedSize = _meal
                                                          ?.sizes
                                                          ?.firstWhere((size) =>
                                                              size.id == id);
                                                      setState(() {});
                                                    },
                                                    sizes: _meal?.sizes ?? [],
                                                    selectedSize: _selectedSize,
                                                  ),
                                                  const SizedBox(height: 8),
                                                },
                                                if (_meal?.extras?.isNotEmpty ??
                                                    false) ...{
                                                  MealExtrasWidget(
                                                    title: tr('extra_options'),
                                                    onSelect: (id) {
                                                      final extra = _meal
                                                          ?.extras
                                                          ?.firstWhere(
                                                              (extra) =>
                                                                  extra.id ==
                                                                  id);
                                                      if (_selectedExtras
                                                          .contains(extra)) {
                                                        _selectedExtras
                                                            .removeWhere((e) =>
                                                                e == extra);
                                                      } else if (_selectedExtras
                                                              .length ==
                                                          2) {
                                                        _selectedExtras
                                                            .removeAt(0);
                                                        _selectedExtras
                                                            .add(extra!);
                                                      } else {
                                                        _selectedExtras
                                                            .add(extra!);
                                                      }
                                                      setState(() {});
                                                    },
                                                    selectedExtras:
                                                        _selectedExtras,
                                                    extras: _meal?.extras ?? [],
                                                  ),
                                                  const SizedBox(height: 16),
                                                },
                                                if ((cubit.orderTogetherMeals
                                                        ?.isNotEmpty ??
                                                    false)) ...{
                                                  Text(
                                                    tr('order_together'),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_DEFAULT,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  SizedBox(
                                                    height: 220,
                                                    child: ListView.builder(
                                                      physics:
                                                          const BouncingScrollPhysics(),
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      itemCount: cubit
                                                              .orderTogetherMeals
                                                              ?.length ??
                                                          0,
                                                      itemBuilder:
                                                          (context, index) {
                                                        final meal = cubit
                                                                .orderTogetherMeals![
                                                            index];
                                                        return OrderTogetherCard(
                                                          key:
                                                              ValueKey(meal.id),
                                                          id: meal.id!,
                                                          imagePath:
                                                              meal.imagePath ??
                                                                  '',
                                                          price:
                                                              meal.price ?? 0,
                                                          title:
                                                              meal.name ?? '',
                                                          onSelected:
                                                              (togetherMeal,
                                                                  isAdd) {
                                                            final index =
                                                                _selectedOrderTogetherMeals
                                                                    .indexWhere((e) =>
                                                                        e.id ==
                                                                        togetherMeal
                                                                            .id);
                                                            if (index == -1) {
                                                              _selectedOrderTogetherMeals
                                                                  .add(
                                                                      togetherMeal);
                                                            } else {
                                                              if (isAdd) {
                                                                _selectedOrderTogetherMeals[
                                                                            index]
                                                                        .quantity =
                                                                    (togetherMeal
                                                                            .quantity ??
                                                                        1);
                                                              } else {
                                                                if ((_selectedOrderTogetherMeals[index]
                                                                            .quantity ??
                                                                        0) >
                                                                    1) {
                                                                  _selectedOrderTogetherMeals[
                                                                          index]
                                                                      .quantity = (_selectedOrderTogetherMeals[index]
                                                                              .quantity ??
                                                                          0) -
                                                                      1;
                                                                } else {
                                                                  _selectedOrderTogetherMeals
                                                                      .removeAt(
                                                                          index);
                                                                }
                                                              }
                                                            }
                                                            setState(() {});
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                },
                                                InputFormField(
                                                  above: true,
                                                  controller: _notesController,
                                                  maxLines: 3,
                                                  labelText: tr('notes'),
                                                  hintText: tr('add_notes'),
                                                  validator: Validator(
                                                    rules: [
                                                      MaxLengthRule(255,
                                                          validationMessage: tr(
                                                              'note_max_length_validation')),
                                                    ],
                                                  ).call,
                                                  onTap: () async {
                                                    await _scrollController
                                                        .animateTo(
                                                      _scrollController.position
                                                              .maxScrollExtent +
                                                          150,
                                                      duration: const Duration(
                                                          milliseconds: 700),
                                                      curve: Curves.easeInOut,
                                                    );
                                                  },
                                                ),
                                                const SizedBox(height: 16),
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            child: Column(
                                              spacing: 24,
                                              children: [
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
                                                                  FontWeight
                                                                      .w700),
                                                    ),
                                                    Text(
                                                      '${_calculatePrice(_meal)} ${tr('rs')}',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelLarge
                                                          ?.copyWith(
                                                              fontSize: Dimensions
                                                                  .FONT_SIZE_DEFAULT,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                    ),
                                                  ],
                                                ),
                                                cartState.isLoading
                                                    ? AppProgressBar()
                                                    : CustomButton(
                                                        onTap: _submit,
                                                        title: tr('add_cart'),
                                                        assetPath:
                                                            'add_to_cart'.toSvg,
                                                      ),
                                                SizedBox(
                                                    height:
                                                        MediaQuery.viewInsetsOf(
                                                                context)
                                                            .bottom)
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                              ],
                            ),
                          ),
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
