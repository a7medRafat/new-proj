import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart';
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/more/my_cars/my_cars_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/payment/payment_screen.dart';
import 'package:jai/features/screens/payment/successfully_ordered_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/add_meal_to_cart_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/cart/cart_meal_card.dart';
import 'package:jai/features/widgets/cards/cart/cart_price_details_widget.dart';
import 'package:jai/features/widgets/cards/cart/receive_type_selector.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
// import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
import 'package:quiver/strings.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.fromNav = false});

  final bool fromNav;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _couponController = TextEditingController();
  bool _autoValidate = false;
  bool _couponAdded = false;

  int _selectedTab = 0;
  CarModel? _carSelected;
  // String? _coupon;

  List<CartDetails>? _meals;
  late MFCardPaymentView mfCardView;

  @override
  void initState() {
    super.initState();
    // initiateSession();
    mfCardView = MFCardPaymentView(cardViewStyle: CardView.cardViewStyle());
    // mfPaymentFormView = MFCardPaymentView(cardViewStyle: cardViewStyle());
    _getData();
  }

  _getData() {
    CartCubit.get(context).getCart();
  }

  _deleteCoupon() {
    final CartCubit cubit = CartCubit.get(context);

    cubit.deleteCoupon();
  }

  _submitCoupon() {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    CartCubit cubit = CartCubit.get(context);

    if (_couponController.text == cubit.appliedCoupon?.code) {
      showCustomSnackBar(tr('using_existing_coupon'), context);
      return;
    }
    cubit.checkCoupon(coupon: _couponController.text);
    _couponAdded = true;
    setState(() {});
    // cubit.applyCoupon(coupon: _couponController.text);
  }

  _calculateTaxAmount() {
    final cart = CartCubit.get(context).cart;

    return ((cart?.paymentSummary?.tax ?? 0) / 100) * (cart?.amount ?? 0);
  }

  _calculateTotalAmount() {
    final cart = CartCubit.get(context).cart;

    return cart?.invoiceShare;
  }

  @override
  Widget build(BuildContext context) {
    CartCubit cubit = CartCubit.get(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('shopping_cart'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: widget.fromNav ? null : const Back(),
        elevation: 0,
        actions: [
          // InkWell(
          //     onTap: () => Navigator.push(
          //         context,
          //         CupertinoPageRoute(
          //             builder: (_) => const YourDestinationScreen())),
          //     child: SvgPicture.asset('route'.toSvg)),
          // const SizedBox(width: 8),
          // InkWell(
          // onTap: () => Navigator.push(context,
          //     CupertinoPageRoute(builder: (_) => const MapScreen())),
          // child: SvgPicture.asset('map'.toSvg)),
          const SizedBox(width: 8),
          BlocBuilder<NotificationsCubit, NotificationsState>(
            buildWhen: (previous, current) =>
                current.isError || current.isLoaded,
            builder: (context, state) {
              bool? hasUnreadMessages = false;

              if (state.isError) {
                hasUnreadMessages = false;
              } else if (state.isLoaded) {
                hasUnreadMessages = state.unreadMessages;
              }
              return InkWell(
                onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                        builder: (_) => const NotificationsScreen())),
                child: SvgPicture.asset(
                  (hasUnreadMessages ?? false
                          ? 'notifications'
                          : 'bell-notification')
                      .toSvg,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocListener<OrdersCubit, OrdersStates>(
        listener: (context, state) {
          if (state is ApplyOrderSuccessState) {
            if (cubit.cart?.skipPayment == true) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => const SuccessfullyOrderedScreen()));
            }
          } else if (state is ApplyOrderErrorState) {
            showCustomSnackBar(state.message, context,
                isError: true, isToast: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
        },
        child: BlocConsumer<CartCubit, CartStates>(
          listener: (context, state) async {
            if (state is GetCartErrorState) {
              showCustomSnackBar(state.message, context,
                  isError: true, isToast: true);
              if (state.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            } else if (state is GetCartSuccessState) {
              _meals = List.of(cubit.cart?.details ?? []);
              _selectedTab = cubit.cart?.deliveryTypeId == 1 ? 0 : 1;
            }
            if (state is ApplyCouponSuccessState) {
              _couponController.text = '';
              _autoValidate = false;
              // if (cubit.cart?.skipPayment == true) {
              //   Navigator.push(
              //       context,
              //       CupertinoPageRoute(
              //           builder: (_) => const SuccessfullyOrderedScreen()));
              // }
            } else if (state is ApplyCouponErrorState) {
              showCustomSnackBar(state.message, context,
                  isError: true, isToast: true);
            } else if (state is DeleteCartItemSuccessState) {
              final CartCubit cubit = CartCubit.get(context);
              cubit.getCart(withoutReload: true);
              cubit.getCartCounts(withoutReload: true);
            }
          },
          builder: (context, state) {
            CartCubit cubit = CartCubit.get(context);
            if (state is GetCartLoadingState ||
                state is DeleteCartItemLoadingState) {
              return Center(
                child: const AppProgressBar(),
              );
            }

            return ((_meals?.isEmpty ?? true) || cubit.cart == null)
                ? Column(
                    children: [
                      Expanded(
                        child: EmptyWidget(
                          title: tr('empty_cart'),
                          assetPath: 'empty_cart'.toSvg,
                        ),
                      ),
                      100.ph,
                    ],
                  )
                : Form(
                    key: _formKey,
                    autovalidateMode: _autoValidate
                        ? AutovalidateMode.always
                        : AutovalidateMode.disabled,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('orders'),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          SlidableAutoCloseBehavior(
                            child: Column(
                              children: _meals
                                      ?.map(
                                        (meal) => CartMealCard(
                                          key: ValueKey(meal.id),
                                          onPressed: () {
                                            showModalBottomSheet(
                                              context: context,
                                              backgroundColor:
                                                  Colors.transparent,
                                              isScrollControlled: true,
                                              useSafeArea: true,
                                              builder: (builder) => BlocProvider<
                                                      MealCubit>(
                                                  create: (_) => MealCubit(),
                                                  child:
                                                      AddMealToCartBottomSheet(
                                                    fromCart: true,
                                                    onUpdate: (quantity) {
                                                      cubit.updateCartItem(
                                                          itemId: meal.id!,
                                                          quantity: quantity);
                                                      _getData();
                                                    },
                                                    context: context,
                                                    quantity:
                                                        meal.quantity ?? 1,
                                                    mealId: meal.meal?.id,
                                                    branchId:
                                                        meal.meal?.branchId,
                                                    isFavorite:
                                                        meal.meal?.favorite ??
                                                            false,
                                                    mealCategoryId: meal
                                                        .meal?.mealCategoryId,
                                                  )),
                                            );
                                          },
                                          onDelete: (id) {
                                            _meals?.removeWhere(
                                                (meal) => meal.id == id);
                                            setState(() {});
                                            CartCubit.get(context)
                                                .deleteCartItem(itemId: id);
                                          },
                                          cartDetails: meal,
                                        ),
                                      )
                                      .toList() ??
                                  [],
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (cubit.cart?.isBranchCarDelivering ?? false) ...{
                            Text(
                              tr('receive_way'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: ReceiveTypeSelector(
                                    onTap: () {
                                      if (_selectedTab == 0) return;
                                      _selectedTab = 0;
                                      _carSelected = null;
                                      setState(() {});
                                      cubit.updateDeliveryType(deliveryType: 1);
                                    },
                                    title: tr('from_store'),
                                    assetPath: 'type_receiving'.toSvg,
                                    selected: _selectedTab == 0,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ReceiveTypeSelector(
                                    onTap: () async {
                                      if (_selectedTab == 1) return;
                                      _selectedTab = 1;
                                      _carSelected = await Navigator.push(
                                          context,
                                          CupertinoPageRoute(
                                              builder: (_) =>
                                                  const MyCarsScreen(
                                                      selector: true)));
                                      if (_carSelected == null) {
                                        _selectedTab = 0;
                                        return;
                                      }
                                      cubit.updateDeliveryType(
                                          deliveryType: 2,
                                          carId: _carSelected!.id!);
                                      setState(() {});
                                    },
                                    title: _carSelected != null ||
                                            cubit.cart?.car != null
                                        ? '(${_carSelected?.type ?? cubit.cart?.car?.type})'
                                        : tr('to_car'),
                                    assetPath: 'type_car'.toSvg,
                                    selected: _selectedTab == 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          },
                          InputFormField(
                            controller: _couponController,
                            above: true,
                            labelText: tr('coupon'),
                            hintText: tr('enter_coupon_code'),
                            fillColor: Theme.of(context).cardColor,
                            onChanged: (v) {
                              _couponAdded = false;
                              setState(() {});
                              return null;
                            },
                            prefixIcon: SvgPicture.asset('coupon'.toSvg),
                            suffixIcon: state is ApplyCouponLoadingState ||
                                    state is CheckCouponLoadingState
                                ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: const AppProgressBar(),
                                  )
                                : InkWell(
                                    onTap: _submitCoupon,
                                    child: Text(
                                      tr('add'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w400),
                                    ),
                                  ),
                            validator: Validator(
                              rules: [
                                RequiredRule(
                                    validationMessage: tr('coupon_validation')),
                              ],
                            ).call,
                          ),
                          const SizedBox(height: 8),
                          if (cubit.appliedCoupon == null && _couponAdded) ...{
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.close,
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isNotBlank(cubit.couponValidation)
                                      ? cubit.couponValidation ?? ''
                                      : tr('wrong_code'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          } else if (cubit.appliedCoupon?.id != null) ...{
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check,
                                      color: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .color,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      cubit.appliedCoupon?.code ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                state is DeleteCouponLoadingState
                                    ? Center(
                                        child: const AppProgressBar(),
                                      )
                                    : TextButton(
                                        onPressed: _deleteCoupon,
                                        style: ButtonStyle(
                                            overlayColor:
                                                WidgetStateProperty.all(
                                                    Theme.of(context)
                                                        .textTheme
                                                        .labelMedium!
                                                        .color!
                                                        .withOpacity(0.1))),
                                        child: Text(
                                          tr('delete'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                  fontSize: Dimensions
                                                      .FONT_SIZE_DEFAULT,
                                                  fontWeight: FontWeight.w700),
                                        ),
                                      ),
                              ],
                            ),
                          },
                          const SizedBox(height: 12),
                          CartPriceDetailsWidget(
                            cart: cubit.cart,
                            coupon: cubit.appliedCoupon,
                          ),
                          const SizedBox(height: 24),
                          CustomButton(
                            onTap: () {
                              cubit.cart?.skipPayment == false
                                  ? Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                          builder: (_) => PaymentScreen(
                                                total: _calculateTotalAmount(),
                                                supplierDetails:
                                                    cubit.cart?.supplierDetails,
                                                mfCardView: mfCardView,
                                              )))
                                  : OrdersCubit.get(context).applyOrder(
                                      skipPayment: true,
                                      invoiceId: null,
                                      paymentId: null,
                                    );
                            },
                            title: tr('pay'),
                          ),
                          100.ph,
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }
}
