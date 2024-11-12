import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/payment/successfully_ordered_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/payment/credit_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/models/supplier_model.dart';
import 'package:logger/logger.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen(
      {super.key,
      this.reorder = false,
      this.isReservation = false,
      this.id,
      this.supplierDetails,
      this.members,
      this.mfCardView,
      this.total,
      this.submitReservation});
  final bool reorder;
  final bool isReservation;
  final Function(String invoiceId, String paymentId)? submitReservation;
  final int? id;
  final List<SupplierModel>? supplierDetails;
  final num? total;
  final String? members;
  final MFCardPaymentView? mfCardView;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final bool _autoValidate = false;
  String? _cardNumber;
  String? _cardHolderName;
  String? _date;
  String? _ccv;
  String? _savedCardCvv;
  String? _selectedPayMethod;
  final bool _saveCard = false;
  int? _selectedCard;
  late List<CreditCard> _creditCards;
  var logger = Logger();
  int _counter = 5;
  Timer? _timer;
  bool _isLoading = true;
  // late MFCardPaymentView mfCardView;
  late String sessionId;
  @override
  void initState() {
    super.initState();
    _initiateMyFatoorah();
    _setTimer();
  }

  _initiateMyFatoorah() async {
    await MFSDK.init(
        myFatoorahApiToken, MFCountry.SAUDIARABIA, MFEnvironment.TEST);

    await initiateSession();
  }

  @override
  void dispose() {
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _timer?.cancel();
    }

    super.dispose();
  }

  void _setTimer() {
    _timer?.cancel(); // Cancel any existing timer
    _counter = 5;

    if (context.mounted)
      setState(() {}); // Trigger initial UI update for the counter

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_counter > 0) {
          _counter--;
        } else {
          timer.cancel();
          _setTimer(); // Restart the timer when counter reaches zero
        }

        if (context.mounted) setState(() {}); // Update UI after each decrement
      },
    );
  }

  // _submit() {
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
  // _formKey.currentState?.save();
  // FocusScope.of(context).unfocus();
  // logger.d(_date);
  // return;
  // pay();
  // final PaymentsCubit paymentsCubit = PaymentsCubit.get(context);
  // // paymentsCubit.applyPayment(
  // //     amount: Utils().formaterDoubleToInteger(widget.total ?? 0));
  //
  // paymentsCubit.executeDirectPayment(
  //   amount: 10,
  //   cardHolderName: 'test',
  //   cardNumber: '5453010000095539',
  //   expiryMonth: '12',
  //   expiryYear: '25',
  //   securityCode: '300',
  //   paymentMethodId: 20,
  // );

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
  // }

  //
  // MFCardViewStyle cardViewStyle() {
  //   MFCardViewStyle cardViewStyle = MFCardViewStyle();
  //   cardViewStyle.cardHeight = 200;
  //   cardViewStyle.hideCardIcons = false;
  //   cardViewStyle.input?.inputMargin = 5;
  //   cardViewStyle.label?.display = true;
  //   cardViewStyle.input?.fontFamily = MFFontFamily.Monaco;
  //   cardViewStyle.label?.fontWeight = MFFontWeight.Heavy;
  //   return cardViewStyle;
  // }

  void _submit() {
    // Create the payment request with session ID and supplier details
    final executePaymentRequest = MFExecutePaymentRequest(
      invoiceValue: widget.total,
      suppliers: widget.supplierDetails
          ?.map(
            (supplier) => MFSupplier(
                supplierCode: supplier.id,
                supplierName: supplier.name,
                depositShare: supplier.depositShare,
                invoiceShare: supplier.invoiceShare,
                proposedShare: supplier.proposedShare),
          )
          .toList(),
      sessionId: sessionId,
    );

    logger.d(
        'Initiating payment for supplier: ${executePaymentRequest.suppliers?.first.supplierName}');

    // Execute the payment request
    widget.mfCardView?.pay(
      executePaymentRequest,
      context.locale.languageCode == 'en'
          ? MFLanguage.ENGLISH
          : MFLanguage.ARABIC,
      (invoiceId) {
        logger.d('Payment initiated, Invoice ID: $invoiceId');
      },
    ).then((paymentResult) {
      // Ensure the result is not null
      // if (paymentResult == null) {
      //   throw Exception('Payment was not completed. Please try again.');

      // }

      final invoiceId = paymentResult.invoiceId?.toString() ?? '';
      final paymentId =
          paymentResult.invoiceTransactions?.first.paymentId ?? '';

      logger
          .d('Payment Success: Invoice ID: $invoiceId, Payment ID: $paymentId');

      if (widget.isReservation) {
        widget.submitReservation?.call(invoiceId, paymentId);
      } else {
        final OrdersCubit cubit = OrdersCubit.get(context);

        if (widget.reorder) {
          cubit.reorder(widget.id!, invoiceId, paymentId);
        } else {
          cubit.applyOrder(
            invoiceId: invoiceId,
            paymentId: paymentId,
          );
        }
      }
    }).catchError((error) {
      // Handle any errors that occur during payment
      final errorMessage = error.message ?? 'An error occurred during payment.';
      logger.e(errorMessage);
      showCustomSnackBar(errorMessage, context, isError: true, isToast: true);
    });
  }

  // initiateSession() async {
  //   final cubit = AuthCubit.get(context);
  //   MFInitiateSessionRequest initiateSessionRequest = MFInitiateSessionRequest(
  //     customerIdentifier: cubit.currentUser?.id.toString(),
  //     saveToken: true,
  //   );
  //   await MFSDK
  //       .initiateSession(initiateSessionRequest, (bin) {
  //         logger.d('hohohoho ${bin.toString()}');
  //       })
  //       .then((value) => {
  //             // loadEmbeddedPayment(value),
  //             sessionId = value.sessionId,
  //             setState(() {}),
  //             logger.d('kokokokok ${value.toString()}'),
  //           })
  //       .catchError(
  //           (error) => {logger.d('eroooooor ${error?.message ?? ''}')});
  // }

  Future<void> initiateSession() async {
    final cubit = AuthCubit.get(context);
    final userId = cubit.currentUser?.id?.toString();

    // Ensure user ID is available before proceeding
    if (userId == null) {
      showCustomSnackBar('User ID is missing.', context, isError: true);
      return;
    }

    // Create session request
    MFInitiateSessionRequest initiateSessionRequest = MFInitiateSessionRequest(
      saveToken: true,
      customerIdentifier: userId,
    );

    // Initialize session with .then() and .catchError()
    await MFSDK
        .initSession(
      initiateSessionRequest,
      context.locale.languageCode == 'en'
          ? MFLanguage.ENGLISH
          : MFLanguage.ARABIC,
    )
        .then((session) {
      // Load embedded payment and store session details
      loadEmbeddedPayment(session);
      sessionId = session.sessionId;
      setState(() {
        _isLoading = false;
      });
      logger.d(
          'Session initiated with card brand: ${session.customerTokens?.first.cardBrand}');
    }).catchError((error) {
      // Display an error message if session initiation fails
      final errorMessage = error?.message ?? 'Failed to initiate session';
      showCustomSnackBar(errorMessage, context, isError: true, isToast: true);
      setState(() {
        _isLoading = false;
      });
    });
  }

  loadEmbeddedPayment(MFInitiateSessionResponse session) {
    loadCardView(session);
    // if (Platform.isIOS) applePayPayment(session);
  }

  loadCardView(MFInitiateSessionResponse session) {
    widget.mfCardView!.load(session, (bin) {
      logger.d('binnnnnnn ${bin.toString()}');
    });
  }

  Widget embeddedCardView() {
    return Stack(
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: SizedBox(
                height: 600,
                width: double.maxFinite,
                child: widget.mfCardView,
              ),
            ),
            widget.isReservation
                ? BlocConsumer<ReservationsCubit, ReservationsStates>(
                    listener: (context, state) async {
                      if (state is AddReservationErrorState) {
                        showCustomSnackBar(state.error, context,
                            isError: true, isToast: true);
                        if (state.statusCode == 401) {
                          Navigator.pushAndRemoveUntil(
                              context,
                              CupertinoPageRoute(
                                  builder: (_) => const LoginScreen()),
                              (route) => false);
                        }
                      } else if (state is AddReservationSuccessState) {
                        Navigator.push(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => SuccessfullyOrderedScreen(
                                      isReservation: widget.isReservation,
                                      members: widget.members,
                                    )));
                      }
                    },
                    builder: (context, state) {
                      if (state is AddReservationLoadingState) {
                        return Center(
                          child: AppProgressBar(),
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
                                  builder: (_) => const LoginScreen()),
                              (route) => false);
                        }
                      } else if (state is ApplyOrderSuccessState) {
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
                          child: AppProgressBar(),
                        );
                      }
                      return _isLoading == false
                          ? CustomButton(
                              onTap: _submit,
                              hasVibration: true,
                              title: tr('confirm_pay'),
                            )
                          : SizedBox.shrink();
                    },
                  ),
          ],
        ),
        if (_isLoading)
          Center(
            child: AppProgressBar(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // mfCardView = MFCardPaymentView(cardViewStyle: cardViewStyle());
    // setState(() {});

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
          return null;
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
          return null;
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
          return null;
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: embeddedCardView(),
      ),
    );
  }
}
