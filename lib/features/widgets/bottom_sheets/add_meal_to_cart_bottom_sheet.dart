import 'dart:developer';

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
import 'package:jai/models/cart_details_model.dart';
import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/meal_size_model.dart';
import 'package:quiver/strings.dart';

class AddMealToCartBottomSheet extends StatefulWidget {
  const AddMealToCartBottomSheet({
    super.key,
    this.count = 1,
    this.selectedSize =0,
    this.selectedExtraId = const [],
    this.cartDetails,
    this.selectedOrderTogethers = const [],
    required this.checkCart,
    required this.meal,
    required this.onUpdate,
    required this.fromCart,
  });

  final MealModel? meal;
  final CartDetails? cartDetails;
  final int selectedSize;
  final Function(num) onUpdate;
  final bool fromCart;
  final int count;
  final List<ExtraModel> selectedExtraId;
  final List<AddMealToCartParams> selectedOrderTogethers;
  final int checkCart;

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

  late num _quantity;
  late num _selectedSizeId;

  late Set<String> _selectedExtraNames = <String>{};

  final List<AddMealToCartParams> _selectedOrderTogetherMeals = [];
  MealModel? _meal;

  // ---------- Helpers ----------
  String _safeName(String? s) => (s ?? '').trim();

  String? _nameById(int id) {
    final list = _meal?.extras ?? const <ExtraModel>[];
    for (final e in list) {
      if (e.id == id) return _safeName(e.name);
    }
    return null;
  }

  // ---------- Submit / Price ----------
  _submit() async {
    if (_formKey.currentState?.validate() == false) return;

    _formKey.currentState?.save();
    final cubit = CartCubit.get(context);

    // في الإرسال: بنحوّل الأسماء المختارة إلى IDs الخاصة بإضافات الوجبة
    final extrasList = _meal?.extras ?? const <ExtraModel>[];
    final selectedExtras = extrasList
        .where((e) => _selectedExtraNames.contains(_safeName(e.name)))
        .toList();

    final List<AddMealToCartParams> extrasData = selectedExtras
        .where((e) => e.id != null)
        .map((e) => AddMealToCartParams(id: e.id!, quantity: _quantity))
        .toList();

    (widget.checkCart == 0)
        ? cubit.addToCart(
      branchId: widget.meal?.branchId ?? 0,
      mealId: widget.meal?.id ?? 0,
      quantity: _quantity,
      notes: _notesController.text,
      sizeId: _selectedSize?.id,
      extras: extrasData,
      orderTogethers: _selectedOrderTogetherMeals,
    )
        : cubit.updateCart(
      branchId: widget.meal?.branchId ?? 0,
      mealId: widget.meal?.id ?? 0,
      quantity: _quantity,
      notes: _notesController.text,
      sizeId: _selectedSize?.id,
      extras: extrasData,
      orderTogethers: _selectedOrderTogetherMeals,
    );
  }

  num _calculatePrice(MealModel? meal) {
    final base = _quantity *
        ((_selectedSize?.offerPrice == null || _selectedSize?.offerPrice == 0
            ? _selectedSize?.price
            : _selectedSize?.offerPrice) ??
            (meal?.offerPrice == null || meal?.offerPrice == 0
                ? (meal?.price ?? 0)
                : (meal?.offerPrice ?? 0)));

    num extrasPrice = 0;
    final extrasList = meal?.extras ?? [];
    for (final extra in extrasList) {
      if (_selectedExtraNames.contains(_safeName(extra.name))) {
        extrasPrice += extra.price ?? 0;
      }
    }

    num togetherPrice = 0;
    for (final selectedTogether in _selectedOrderTogetherMeals) {
      togetherPrice +=
          (selectedTogether.price ?? 0) * (selectedTogether.quantity ?? 1);
    }

    return base + (_quantity * extrasPrice) + togetherPrice;
  }

  // ---------- Lifecycle ----------
  @override
  void initState() {
    super.initState();
    _favorite = widget.meal?.favorite ?? false;
    if(widget.selectedSize != 0){
      _selectedSizeId = widget.selectedSize;
    }


    _selectedExtraNames = widget.selectedExtraId
        .map((e) => _safeName(e.name))
        .where((s) => s.isNotEmpty)
        .toSet();

    _selectedOrderTogetherMeals.addAll(widget.selectedOrderTogethers);
    log('Selected Extra NAMES from cart: $_selectedExtraNames');
    debugPrint('[SHEET INIT] incoming selectedOrderTogethers → ${widget.selectedOrderTogethers}');
    debugPrint('[SHEET INIT] _selectedOrderTogetherMeals → $_selectedOrderTogetherMeals');
    _getData();
  }

  _getData() async {
    final cubit = MealCubit.get(context);
    _meal = widget.meal;
    _quantity = widget.cartDetails?.quantity ?? widget.count;
    _favorite = widget.meal?.favorite ?? false;

    final mealExtras = _meal?.extras ?? [];
    debugPrint('[INIT] Meal extras count: ${mealExtras.length}');
    debugPrint('[INIT] Meal extras names: ${mealExtras.map((e) => e.name).toList()}');
    debugPrint('[INIT] Meal extras ids: ${mealExtras.map((e) => e.id).toList()}');

    setState(() {});

    _selectedSize = _meal?.sizes?.firstWhere(
          (size) => size.id == _selectedSizeId,
      orElse: () => MealSizeModel(id: _selectedSizeId.toInt(), price: 0, offerPrice: 0),
    );

    cubit.getOrderTogetherMeals(
      branchId: widget.meal?.branchId ?? 0,
      mealCategoryId: widget.meal?.mealCategoryId ?? 0,
    );
  }

  // ---------- UI ----------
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
                  (route) => false,
            );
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
                      Navigator.of(context).pop();
                    },
                    onCancel: () {},
                  ),
                );
              } else if (cartState.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              } else {
                showCustomSnackBar(
                  cartState.errorMessage ?? tr('server_error'),
                  context,
                  isError: true,
                  isToast: true,
                );
              }
            } else if (cartState.isAddItemLoaded) {
              if (widget.fromCart == true) widget.onUpdate(_quantity);
              Navigator.of(context).pop();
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
                            minHeight: constraints.maxHeight,
                          ),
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
                                            imageUrl: _meal?.imagePath ?? '',
                                            height: 80.h,
                                            width: 80.w,
                                            fit: BoxFit.cover,
                                            imageBuilder: (context, imageProvider) => Container(
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(15),
                                                image: DecorationImage(
                                                  image: imageProvider,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            progressIndicatorBuilder: (context, url, downloadProgress) =>
                                            const AppProgressBar(),
                                            errorWidget: (context, url, error) => const Icon(Icons.error),
                                          ),
                                          const SizedBox(width: 12),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _meal?.name ?? '',
                                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  if (_selectedSize?.price != null || _meal?.price != null) ...{
                                                    Text(
                                                      '${_selectedSize?.price ?? _meal?.price} ${tr('rs')}',
                                                      style: ((_meal?.offerPrice ?? 0) > 0 && _selectedSize == null) ||
                                                          ((_selectedSize?.offerPrice ?? 0) > 0 && _selectedSize != null)
                                                          ? Theme.of(context).textTheme.displayMedium?.copyWith(
                                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                                        fontWeight: FontWeight.w700,
                                                        decoration: TextDecoration.lineThrough,
                                                      )
                                                          : Theme.of(context).textTheme.displayMedium?.copyWith(
                                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  },
                                                  if (((_meal?.offerPrice ?? 0) > 0 && _selectedSize == null) ||
                                                      ((_selectedSize?.offerPrice ?? 0) > 0 && _selectedSize != null)) ...{
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '${_selectedSize?.offerPrice ?? _meal?.offerPrice} ${tr('rs')}',
                                                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  },
                                                ],
                                              ),
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    tr('quantity'),
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                      fontWeight: FontWeight.w700,
                                                    ),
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
                                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    onPressed: () {
                                                      if (_quantity == 1) return;
                                                      _quantity--;
                                                      setState(() {});
                                                    },
                                                    icon: SvgPicture.asset(
                                                      'minus'.toSvg,
                                                      color: _quantity == 1 ? null : ColorsManager.primaryTeal,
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
                                          unSelectedColor: ColorsManager.primaryColor,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                mealState is meal_state.GetMealDetailsLoadingState ||
                                    mealState is meal_state.GetMealsLoadingState
                                    ? const AppProgressBar()
                                    : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 8,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child: Column(
                                        spacing: 8,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (isNotBlank(_meal?.note)) ...{
                                            Text(
                                              tr('desc'),
                                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              _meal?.note ?? '',
                                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          },
                                          Text(
                                            tr('preparing_time'),
                                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            Utils.getProcessingTimeText(_meal?.processingTime, context),
                                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                              fontSize: Dimensions.FONT_SIZE_SMALL,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          if (_meal?.sizes?.isNotEmpty ?? false) ...{
                                            MealSizesWidget(
                                              title: tr('size'),
                                              onSelect: (id) {
                                                if (_selectedSize?.id == id) return;
                                                _selectedSize = _meal?.sizes?.firstWhere((size) => size.id == id);
                                                setState(() {});
                                              },
                                              sizes: _meal?.sizes ?? [],
                                              selectedSize: _selectedSize,
                                            ),
                                            const SizedBox(height: 8),
                                          },
                                          if (_meal?.extras?.isNotEmpty ?? false) ...{
                                            MealExtrasWidget(
                                              title: tr('extra_options'),
                                              onSelect: (id) {
                                                final name = _nameById(id);
                                                if (name == null || name.isEmpty) return;

                                                debugPrint('[onSelect] tap id=$id name="$name"');
                                                debugPrint('[onSelect] BEFORE names=$_selectedExtraNames');

                                                if (_selectedExtraNames.contains(name)) {
                                                  _selectedExtraNames.remove(name);
                                                } else {
                                                  // حد أقصى 2 (لو شرطك)
                                                  if (_selectedExtraNames.length == 2) {
                                                    final removedName = _selectedExtraNames.first;
                                                    _selectedExtraNames.remove(removedName);
                                                    debugPrint('[onSelect] limit reached → removed "$removedName"');
                                                  }
                                                  _selectedExtraNames.add(name);
                                                }

                                                debugPrint('[onSelect] AFTER  names=$_selectedExtraNames');
                                                setState(() {});
                                              },
                                              selectedExtraNames: _selectedExtraNames,
                                              extras: _meal?.extras ?? [],
                                            ),
                                            const SizedBox(height: 8),
                                          },
                                          if ((cubit.orderTogetherMeals?.isNotEmpty ?? false)) ...{
                                            Text(
                                              tr('order_together'),
                                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 260.h,
                                              child: ListView.builder(
                                                physics: const BouncingScrollPhysics(),
                                                scrollDirection: Axis.horizontal,
                                                itemCount: cubit.orderTogetherMeals?.length ?? 0,
                                                itemBuilder: (context, index) {
                                                  final meal = cubit.orderTogetherMeals![index];

                                                  // نشوف لو الوجبة موجودة في _selectedOrderTogetherMeals
                                                  final existing = _selectedOrderTogetherMeals.firstWhere(
                                                        (e) => e.id == meal.id,
                                                    orElse: () => AddMealToCartParams(id: meal.id!, quantity: 0, price: meal.price ?? 0),
                                                  );

                                                  return OrderTogetherCard(
                                                    key: ValueKey(meal.id),
                                                    id: meal.id!,
                                                    imagePath: meal.imagePath ?? '',
                                                    price: meal.price ?? 0,
                                                    title: meal.name ?? '',
                                                    initialQuantity: existing.quantity!.toInt() ?? 0, // pre-fill الكمية
                                                    onSelected: (togetherMeal, isAdd) {
                                                      debugPrint('[onSelected] before update → $_selectedOrderTogetherMeals');
                                                      final i = _selectedOrderTogetherMeals.indexWhere((e) => e.id == togetherMeal.id);
                                                      if (i == -1) {
                                                        _selectedOrderTogetherMeals.add(togetherMeal);
                                                      } else {
                                                        if (isAdd) {
                                                          _selectedOrderTogetherMeals[i].quantity = (togetherMeal.quantity ?? 1);
                                                        } else {
                                                          if ((_selectedOrderTogetherMeals[i].quantity ?? 0) > 1) {
                                                            _selectedOrderTogetherMeals[i].quantity =
                                                                (_selectedOrderTogetherMeals[i].quantity ?? 0) - 1;
                                                          } else {
                                                            _selectedOrderTogetherMeals.removeAt(i);
                                                          }
                                                        }
                                                      }
                                                      debugPrint('[onSelected] after update → $_selectedOrderTogetherMeals');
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
                                                MaxLengthRule(
                                                  255,
                                                  validationMessage: tr('note_max_length_validation'),
                                                ),
                                              ],
                                            ).call,
                                            onTap: () async {
                                              await _scrollController.animateTo(
                                                _scrollController.position.maxScrollExtent + 150,
                                                duration: const Duration(milliseconds: 700),
                                                curve: Curves.easeInOut,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Column(
                                        spacing: 24,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                '${tr('total_price')}: ',
                                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                '${_calculatePrice(_meal)} ${tr('rs')}',
                                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                          cartState.isLoading
                                              ? const AppProgressBar()
                                              : CustomButton(
                                            onTap: _submit,
                                            title: tr('add_cart'),
                                            assetPath: 'add_to_cart'.toSvg,
                                          ),
                                          SizedBox(
                                            height: MediaQuery.viewInsetsOf(context).bottom,
                                          ),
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
