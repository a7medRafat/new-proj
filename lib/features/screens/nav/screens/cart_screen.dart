import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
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
import 'package:jai/features/widgets/pop_ups/confirm_cancel_popup.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:jai/models/coupon_model.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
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

  CarModel? _carSelected;
  // String? _coupon;

  late MFCardPaymentView mfCardView;
  late CartCubit cubit;

  @override
  void initState() {
    super.initState();
    // initiateSession();
    mfCardView = MFCardPaymentView(cardViewStyle: CardView.cardViewStyle());
    // mfPaymentFormView = MFCardPaymentView(cardViewStyle: cardViewStyle());
    _getData();
  }

  _getData() {
    cubit = CartCubit.get(context);
    cubit.getCart();
  }

  _deleteCoupon(int? couponId) {
    cubit.deleteCoupon(couponId);
  }

  _submitCoupon(CouponModel? appliedCoupon) {
    if (_formKey.currentState?.validate() == false) {
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    if (_couponController.text == appliedCoupon?.code) {
      showCustomSnackBar(tr('using_existing_coupon'), context);
      return;
    }
    cubit.checkCoupon(coupon: _couponController.text);
    // setState(() {});
    // cubit.applyCoupon(coupon: _couponController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorsManager.scaffoldBackgroundColor,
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
            if (state.skipPayment == true) {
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
        child: BlocConsumer<CartCubit, CartState>(
          listener: (context, state) async {
            if (state.isError ||
                // state.isCouponError ||
                state.isDeleteCouponError) {
              showCustomSnackBar(
                  state.errorMessage ?? tr('server_error'), context,
                  isError: true, isToast: true);
              if (state.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            }
            if (state.isCouponLoaded) {
              _couponController.text = '';
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return Center(
                child: const AppProgressBar(),
              );
            } else if (state.isError) {
              return Center(
                child: Text(
                  state.errorMessage.toString(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_LARGE,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              );
            }
            List<CartDetails> meals = state.cart?.details ?? [];
            return ((meals.isEmpty) || state.cart == null)
                ? Column(
                    children: [
                      Expanded(
                        child: EmptyWidget(
                          title: tr('empty_cart'),
                          assetPath: 'empty_cart'.toSvg,
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  )
                : Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          // Title for the orders section
                          Text(
                            tr('orders'),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          SlidableAutoCloseBehavior(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(0),
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: meals.length,
                              itemBuilder: (context, index) {
                                CartDetails meal = meals[index];
                                int? quantity = meal.quantity;
                                return CartMealCard(
                                  key: ValueKey(meal.id),
                                  onPressed: () {
                                    if (meal.meal?.orderTogether == false) {
                                      showModalBottomSheet(
                                        context: context,
                                        backgroundColor: Colors.transparent,
                                        isScrollControlled: true,
                                        useSafeArea: true,
                                        builder: (builder) =>
                                            BlocProvider<MealCubit>(
                                          create: (_) => MealCubit(),
                                          child: AddMealToCartBottomSheet(
                                            fromCart: true,
                                            onUpdate: (quantity) async {
                                              await cubit.getCart(
                                                  withoutReload: true);
                                            },
                                            meal: meal.meal,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  onDelete: (item) {
                                    if (item.meal?.orderTogether == false &&
                                        cubit.isLastMainMeal()) {
                                      showDialog(
                                          context: context,
                                          builder: (_) => ConfirmCancelPopUp(
                                                title: tr(
                                                    'order_together_delete_warning'),
                                                onConfirm: () {
                                                  cubit.deleteCart();
                                                  Navigator.pop(context);
                                                },
                                                onCancel: () {},
                                              ));
                                    } else {
                                      setState(() {
                                        meals.removeWhere(
                                            (meal) => meal.id == item.id);
                                      });
                                      cubit.deleteCartItem(itemId: item.id!);
                                    }
                                  },
                                  cartDetails:
                                      meal, // Pass the meal details to the card
                                );
                              },
                            ),
                          ),
                          if (state.cart?.isBranchCarDelivering ?? false) ...{
                            Text(
                              tr('receive_way'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w700),
                            ),
                            Row(
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: ReceiveTypeSelector(
                                    onTap: () {
                                      if (state.cart?.deliveryTypeId == 1) {
                                        return;
                                      }

                                      // setState(() {
                                      //   _carSelected = null;
                                      // });
                                      cubit.updateDeliveryType(
                                          deliveryType: 1,
                                          cartId: state.cart?.id);
                                    },
                                    title: tr('from_store'),
                                    assetPath: 'type_receiving'.toSvg,
                                    selected: state.cart?.deliveryTypeId == 1,
                                  ),
                                ),
                                Expanded(
                                  child: ReceiveTypeSelector(
                                    onTap: () async {
                                      _carSelected = await Navigator.push(
                                          context,
                                          CupertinoPageRoute(
                                              builder: (_) =>
                                                  const MyCarsScreen(
                                                      selector: true)));
                                      if (_carSelected == null) {
                                        return;
                                      }
                                      cubit.updateDeliveryType(
                                          deliveryType: 2,
                                          carId: _carSelected?.id!,
                                          cartId: state.cart?.id);
                                      // setState(() {});
                                    },
                                    title: (state.cart?.deliveryTypeId == 2 &&
                                            (_carSelected != null ||
                                                state.cart?.car != null))
                                        ? '(${_carSelected?.type ?? state.cart?.car?.type})'
                                        : tr('to_car'),
                                    assetPath: 'type_car'.toSvg,
                                    selected: state.cart?.deliveryTypeId == 2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          },
                          InputFormField(
                            controller: _couponController,
                            above: true,
                            labelText: tr('coupon'),
                            hintText: tr('enter_coupon_code'),
                            fillColor: Theme.of(context).cardColor,
                            prefixIcon: SvgPicture.asset('coupon'.toSvg),
                            onChanged: (notes) {
                              if (state.isCouponError) {
                                cubit.clearCouponError();
                              }
                              return null;
                            },
                            suffixIcon: state.isCouponLoading
                                ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: const AppProgressBar(),
                                  )
                                : InkWell(
                                    onTap: () {
                                      _submitCoupon(state.appliedCoupon);
                                    },
                                    child: Text(
                                      tr('add'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w400,
                                              color: ColorsManager.primaryTeal),
                                    ),
                                  ),
                            validator: Validator(
                              rules: [
                                RequiredRule(
                                    validationMessage: tr('coupon_validation')),
                              ],
                            ).call,
                          ),
                          if (state.isCouponError) ...{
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
                                  isNotBlank(state.couponValidation)
                                      ? state.couponValidation ?? ''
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
                          } else if (state.appliedCoupon?.id != null) ...{
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                      state.appliedCoupon?.code ?? '',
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
                                if (state.isDeleteCouponLoading) ...{
                                  Center(
                                    child: const AppProgressBar(),
                                  )
                                },
                                if (state.appliedCoupon?.code != null) ...{
                                  TextButton(
                                    onPressed: () {
                                      _deleteCoupon(state.appliedCoupon?.id);
                                    },
                                    style: ButtonStyle(
                                        overlayColor: WidgetStateProperty.all(
                                            Theme.of(context)
                                                .textTheme
                                                .labelMedium!
                                                .color!
                                                .withValues(alpha: 0.1))),
                                    child: Text(
                                      tr('delete'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                }
                              ],
                            ),
                          },
                          CartPriceDetailsWidget(
                            cart: state.cart,
                            coupon: state.appliedCoupon,
                          ),
                          const SizedBox(height: 24),
                          CustomButton(
                            onTap: () {
                              state.cart?.skipPayment == false
                                  ? Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                          builder: (_) => PaymentScreen(
                                                total: state.cart?.invoiceShare,
                                                supplierDetails:
                                                    state.cart?.supplierDetails,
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
                          const SizedBox(height: 100),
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
