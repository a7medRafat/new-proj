import 'dart:async';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/cubit/payments/payments_cubit.dart';
import 'package:jai/cubit/payments/payments_states.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/payment/add_new_card_screen.dart';
import 'package:jai/features/screens/payment/successfully_ordered_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/payment/credit_card.dart';
import 'package:jai/features/widgets/cards/payment/payment_form.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen(
      {super.key,
      this.reorder = false,
      this.isReservation = false,
      this.id,
      this.members,
      this.total,
      this.submitReservation});
  final bool reorder;
  final bool isReservation;
  final VoidCallback? submitReservation;
  final int? id;
  final num? total;
  final String? members;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  String? _cardNumber;
  String? _cardHolderName;
  String? _date;
  String? _ccv;
  String? _savedCardCvv;
  String? _selectedPayMethod;
  bool _saveCard = false;
  int? _selectedCard;
  late List<CreditCard> _creditCards;

  int _counter = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final data = MFSDK.init(
        myFatoorahApiToken, MFCountry.SAUDIARABIA, MFEnvironment.TEST);
    debugPrint(data.toString());
    _setTimer();
  }

  _setTimer() {
    _timer?.cancel();
    _counter = 5;
    if (mounted) setState(() {});

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_counter > 0) {
        _counter--;
      } else if (_counter == 0) {
        final PaymentsCubit paymentsCubit = PaymentsCubit.get(context);
        paymentsCubit.getPayment();
        _setTimer();
      }

      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  _submit() {
    // if (!_formKey.currentState!.validate()) {
    //   if (!_autoValidate) setState(() => _autoValidate = true);
    //   return;
    // }
    // if ((_selectedCard != null && isBlank(_savedCardCvv)) ||
    //     _savedCardCvv?.length != 3) {
    //   if (_savedCardCvv?.length != 3) {
    //     showCustomSnackBar(tr('ccv_length_validation'), context);
    //     return;
    //   }
    //   showCustomSnackBar(tr('enter_cvv'), context, bottomPadding: 100);
    //   return;
    // }
    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();
    // print(_date);
    // return;
    final PaymentsCubit paymentsCubit = PaymentsCubit.get(context);
    // paymentsCubit.applyPayment(
    //     amount: Utils().formaterDoubleToInteger(widget.total ?? 0));

    paymentsCubit.executeDirectPayment(
      amount: 10,
      cardHolderName: 'test',
      cardNumber: '5453010000095539',
      expiryMonth: '12',
      expiryYear: '25',
      securityCode: '300',
      paymentMethodId: 20,
    );

    // paymentsCubit.executeDirectPayment(
    //   amount: widget.total?.toDouble() ?? 10,
    //   cardHolderName: _cardHolderName ?? 'test',
    //   cardNumber: _cardNumber ?? '5453010000095539',
    //   expiryMonth: _date ?? '12',
    //   expiryYear: _date ?? '25',
    //   securityCode: _savedCardCvv ?? '300',
    //   paymentMethodId: 2,
    // );
    // if (widget.isReservation) {
    //   widget.submitReservation!();
    // } else {
    //   OrdersCubit cubit = OrdersCubit.get(context);
    //   if (widget.reorder) {
    //     cubit.reorder(widget.id!);
    //   } else {
    //     cubit.applyOrder();
    //   }
    // }
  }

  @override
  Widget build(BuildContext context) {
    _creditCards = [
      CreditCard(
        onTap: () {
          if (_selectedCard == 0) {
            _selectedCard = null;
            _savedCardCvv = null;
            setState(() {});
            return;
          }
          _selectedCard = 0;
          _savedCardCvv = null;
          setState(() {});
        },
        groupTag: 'payment',
        onDelete: (index) {
          _creditCards
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        onCVVChanged: (cvv) {
          _savedCardCvv = cvv;
          setState(() {});
        },
        index: 0,
        selected: _selectedCard == 0,
      ),
      CreditCard(
        onTap: () {
          if (_selectedCard == 1) {
            _selectedCard = null;
            _savedCardCvv = null;
            setState(() {});
            return;
          }
          _selectedCard = 1;
          _savedCardCvv = null;
          setState(() {});
        },
        groupTag: 'payment',
        onDelete: (index) {
          _creditCards
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        onCVVChanged: (cvv) {
          _savedCardCvv = cvv;
          setState(() {});
        },
        index: 1,
        selected: _selectedCard == 1,
      ),
      CreditCard(
        onTap: () {
          if (_selectedCard == 2) {
            _selectedCard = null;
            _savedCardCvv = null;
            setState(() {});
            return;
          }
          _selectedCard = 2;
          _savedCardCvv = null;
          setState(() {});
        },
        groupTag: 'payment',
        onDelete: (index) {
          _creditCards
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        onCVVChanged: (cvv) {
          _savedCardCvv = cvv;
          setState(() {});
        },
        index: 2,
        selected: _selectedCard == 2,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('payment_ways'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
        actions: [
          InkWell(
              onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => const YourDestinationScreen())),
              child: SvgPicture.asset('route'.toSvg)),
          // 8.pw,
          // InkWell(
          // onTap: () => Navigator.push(context,
          //     CupertinoPageRoute(builder: (_) => const MapScreen())),
          // child: SvgPicture.asset('map'.toSvg)),
          8.pw,
          InkWell(
              onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => const NotificationsScreen())),
              child: SvgPicture.asset('notifications'.toSvg)),
          8.pw,
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                  minHeight: constraints.maxHeight),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autoValidate
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DottedBorder(
                            borderType: BorderType.RRect,
                            dashPattern: const [8],
                            color:
                                Theme.of(context).primaryColor.withOpacity(0.2),
                            radius: const Radius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Theme.of(context).cardColor,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr('my_cards'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_DEFAULT,
                                            fontWeight: FontWeight.w700),
                                  ),
                                  16.ph,
                                  if (_creditCards.isEmpty)
                                    Center(
                                      child: Text(
                                        tr('no_cards'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                                fontSize: Dimensions
                                                    .FONT_SIZE_DEFAULT,
                                                fontWeight: FontWeight.w400),
                                      ),
                                    )
                                  else
                                    SlidableAutoCloseBehavior(
                                      child: Column(
                                        children: _creditCards
                                            .map((creditCard) => creditCard)
                                            .toList(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                        builder: (_) =>
                                            const AddNewCardScreen())),
                                child: Row(
                                  children: [
                                    Icon(Icons.add,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary),
                                    4.pw,
                                    Text(
                                      tr('add_new_card'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_DEFAULT,
                                              fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_selectedCard == null)
                            PaymentForm(
                              onCardHolderNameSaved: (value) =>
                                  _cardHolderName = value,
                              onCardNumbersSaved: (value) =>
                                  _cardNumber = value,
                              onExpiryDateSaved: (value) => _date = value,
                              onCCVSaved: (value) => _ccv = value,
                              onSaveCard: (value) {
                                _saveCard = value;
                                setState(() {});
                              },
                              onPayMethodSelected: (value) =>
                                  _selectedPayMethod = value,
                            ),
                          24.ph,
                        ],
                      ),
                      BlocConsumer<PaymentsCubit, PaymentsStates>(
                        listener: (context, state) async {
                          if (state is ApplyPaymentErrorState) {
                            showCustomSnackBar(state.error, context,
                                isError: true, isToast: true);
                          } else if (state is ApplyPaymentSuccessState) {
                            final PaymentsCubit paymentsCubit =
                                PaymentsCubit.get(context);
                            paymentsCubit.getPayment();
                          }
                          // else if (state is ApplyPaymentPendingState ||
                          //     _counter == 0) {
                          //   print('kokokokokokokok ');
                          //
                          //   if (_counter == 0) {
                          //     final PaymentsCubit paymentsCubit =
                          //         PaymentsCubit.get(context);
                          //     paymentsCubit.getPayment();
                          //     _setTimer();
                          //     setState(() {});
                          //   }
                          // }
                          // else if (state is ApplyPaymentSuccessState) {
                          //   final PaymentsCubit paymentsCubit =
                          //       PaymentsCubit.get(context);
                          //   paymentsCubit.getPayment();
                          // }
                          else if (state is GetPaymentSuccessState) {
                            final OrdersCubit cubit = OrdersCubit.get(context);
                            final PaymentsCubit paymentsCubit =
                                PaymentsCubit.get(context);
                            await closeInAppWebView();

                            if (widget.isReservation) {
                              widget.submitReservation!();
                            } else {
                              if (widget.reorder) {
                                await cubit.reorder(widget.id!);
                              } else {
                                await cubit.applyOrder();
                              }
                            }
                            paymentsCubit.lastPaymentId = null;
                          } else if (state is GetPaymentErrorState) {
                            final PaymentsCubit cubit =
                                PaymentsCubit.get(context);
                            cubit.lastPaymentId = null;

                            showCustomSnackBar(tr('payment_failed'), context,
                                isError: true, isToast: true);
                            await closeInAppWebView();
                          }
                        },
                        builder: (context, state) {
                          if (state is ApplyPaymentLoadingState) {
                            return Center(
                              child: Platform.isAndroid
                                  ? const CircularProgressIndicator()
                                  : const CupertinoActivityIndicator(),
                            );
                          }
                          return widget.isReservation
                              ? BlocConsumer<ReservationsCubit,
                                  ReservationsStates>(
                                  listener: (context, state) async {
                                    if (state is AddReservationErrorState) {
                                      showCustomSnackBar(state.error, context,
                                          isError: true, isToast: true);
                                      if (state.statusCode == 401) {
                                        Navigator.pushAndRemoveUntil(
                                            context,
                                            CupertinoPageRoute(
                                                builder: (_) =>
                                                    const LoginScreen()),
                                            (route) => false);
                                      }
                                    } else if (state
                                        is AddReservationSuccessState) {
                                      Navigator.push(
                                          context,
                                          CupertinoPageRoute(
                                              builder: (_) =>
                                                  SuccessfullyOrderedScreen(
                                                    isReservation:
                                                        widget.isReservation,
                                                    members: widget.members,
                                                  )));
                                    }
                                  },
                                  builder: (context, state) {
                                    if (state is AddReservationLoadingState) {
                                      return Center(
                                        child: Platform.isAndroid
                                            ? const CircularProgressIndicator()
                                            : const CupertinoActivityIndicator(),
                                      );
                                    }
                                    return CustomButton(
                                      onTap: _submit,
                                      hasVibration: true,
                                      title: tr('confirm_pay'),
                                    );
                                  },
                                )
                              : BlocConsumer<OrdersCubit, OrdersStates>(
                                  listener: (context, state) async {
                                    if (state is ApplyOrderErrorState) {
                                      showCustomSnackBar(state.error, context,
                                          isError: true, isToast: true);
                                      if (state.statusCode == 401) {
                                        Navigator.pushAndRemoveUntil(
                                            context,
                                            CupertinoPageRoute(
                                                builder: (_) =>
                                                    const LoginScreen()),
                                            (route) => false);
                                      }
                                    } else if (state
                                        is ApplyOrderSuccessState) {
                                      Navigator.push(
                                          context,
                                          CupertinoPageRoute(
                                              builder: (_) =>
                                                  const SuccessfullyOrderedScreen()));
                                    }
                                  },
                                  builder: (context, state) {
                                    if (state is ApplyOrderLoadingState) {
                                      return Center(
                                        child: Platform.isAndroid
                                            ? const CircularProgressIndicator()
                                            : const CupertinoActivityIndicator(),
                                      );
                                    }
                                    return CustomButton(
                                      onTap: _submit,
                                      hasVibration: true,
                                      title: tr('confirm_pay'),
                                    );
                                  },
                                );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
