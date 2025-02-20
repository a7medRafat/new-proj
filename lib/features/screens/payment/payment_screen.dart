import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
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
  MFApplePayButton? mfApplePayButton;
  String? _savedCardCvv;
  int? _selectedCard;
  late List<CreditCard> _creditCards;
  final logger = Logger();
  int _counter = 5;
  Timer? _timer;

  bool _isLoading = true;
  // late MFCardPaymentView mfCardView;
  late String sessionId;
  String environment = MFEnvironment.TEST;
  @override
  void initState() {
    super.initState();
    _initiateMyFatoorah();
    _setTimer();
    if (Platform.isIOS) {
      mfApplePayButton = MFApplePayButton(
        applePayStyle: MFApplePayStyle(),
      );
      Duration(seconds: 1);
      applePayPayment();
    }
  }

  _initiateMyFatoorah() async {
    await MFSDK.init(
        environment == MFEnvironment.TEST
            ? myFatoorahApiTestToken
            : myFatoorahApiLiveToken,
        MFCountry.SAUDIARABIA,
        environment);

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

    if (mounted) setState(() {}); // Trigger initial UI update for the counter

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_counter > 0) {
          _counter--;
        } else {
          timer.cancel();
          _setTimer(); // Restart the timer when counter reaches zero
        }

        if (mounted) setState(() {}); // Update UI after each decrement
      },
    );
  }

  String _translateErrorMessage(String error) {
    Map<String, String> errorTranslations = {
      "Invalid card number": tr('error_invalid_card_number'),
      "Insufficient funds": tr('error_insufficient_funds'),
      "Card expired": tr('error_card_expired'),
      "Transaction declined": tr('error_transaction_declined'),
      "Invalid CVV": tr('error_invalid_cvv'),
      "Payment gateway unavailable": tr('error_gateway_unavailable'),
      "Payment was not completed. Please try again.":
          tr('error_payment_failed'),
      "Card details are invalid or missing!": tr('error_card_details_invalid'),
    };

    // Return the translated message if available, else return a generic error
    return errorTranslations[error] ?? tr('error_generic_payment');
  }

  void _submit() {
    setState(() {
      _isLoading = true;
    });

    // Create the payment request with session ID and supplier details

    var suppliers = widget.supplierDetails
        ?.map(
          (supplier) => MFSupplier(
              supplierCode: supplier.id,
              supplierName: supplier.name,
              depositShare: supplier.depositShare,
              invoiceShare: supplier.invoiceShare ?? widget.total,
              proposedShare: supplier.proposedShare),
        )
        .toList();
    final executePaymentRequest = MFExecutePaymentRequest();
    executePaymentRequest.sessionId = sessionId;
    executePaymentRequest.invoiceValue = widget.total;
    executePaymentRequest.suppliers = suppliers;
    logger.d(
        'Initiating payment for supplier: ${executePaymentRequest.suppliers}');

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
            skipPayment: false,
            invoiceId: invoiceId,
            paymentId: paymentId,
          );
        }
      }
    }).catchError((error) {
      // Handle any errors that occur during payment
      String errorMessage =
          error.message ?? 'An error occurred during payment.';

      // Translate error messages
      String translatedMessage = _translateErrorMessage(errorMessage);

      showCustomSnackBar(translatedMessage, context,
          isError: true, isToast: true);
      setState(() {
        _isLoading = false;
      });
    });
  }

  //apple pay
  void applePayPayment() async {
    MFExecutePaymentRequest executePaymentRequest =
        MFExecutePaymentRequest(invoiceValue: widget.total);
    executePaymentRequest.displayCurrencyIso =
        MFCurrencyISO.SAUDIARABIA_SAR; // اختيار العملة

    await mfApplePayButton
        ?.applePayPayment(
          executePaymentRequest,
          context.locale.languageCode == 'en'
              ? MFLanguage.ENGLISH
              : MFLanguage.ARABIC,
          (invoiceId) {
            debugPrint('Payment Success: Invoice ID: $invoiceId');
            // قم بتنفيذ الإجراءات اللازمة بعد نجاح الدفع
            if (widget.isReservation) {
              widget.submitReservation?.call(invoiceId, 'ApplePay');
            } else {
              final OrdersCubit cubit = OrdersCubit.get(context);
              if (widget.reorder) {
                cubit.reorder(widget.id!, invoiceId, 'ApplePay');
              } else {
                cubit.applyOrder(
                  skipPayment: false,
                  invoiceId: invoiceId,
                  paymentId: 'ApplePay',
                );
              }
            }
          },
        )
        .then((value) => logger.d(value.toString()))
        .catchError((error) {
          String errorMessage =
              error.message ?? 'An error occurred during Apple Pay payment.';
          showCustomSnackBar(errorMessage, context,
              isError: true, isToast: true);
          setState(() {
            _isLoading = false;
          });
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
      final errorMessage = error?.message ?? 'Failed to initiate session';
      if (errorMessage == "No element") {
        setState(() => _isLoading = false);
        return;
      }
      showCustomSnackBar(errorMessage, context, isError: true, isToast: true);
      setState(() => _isLoading = false);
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

  Widget applePayView() {
    return Column(
      children: [
        SizedBox(
          height: 50, // ارتفاع زر Apple Pay
          child: mfApplePayButton,
        ),
        // CustomButton(
        //   title: tr('pay_with_apple_pay'),
        //   onTap: applePayPayment,
        //   hasVibration: true,
        // )
      ],
    );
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
            if (Platform.isIOS) ...{
              applePayView(),
            },
            widget.isReservation
                ? BlocConsumer<ReservationsCubit, ReservationsStates>(
                    listener: (context, state) async {
                      if (state is AddReservationErrorState) {
                        showCustomSnackBar(state.message, context,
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
                        return const AppProgressBar();
                      }
                      return _isLoading
                          ? const AppProgressBar() // عرض اللودينج إذا كان `_isLoading = true`
                          : CustomButton(
                              onTap: _submit,
                              hasVibration: true,
                              title: tr('confirm_pay'),
                            );
                    },
                  )
                : BlocConsumer<OrdersCubit, OrdersStates>(
                    listener: (context, state) async {
                      if (state is ApplyOrderErrorState) {
                        showCustomSnackBar(state.message, context,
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
                        _isLoading = true;
                        return const AppProgressBar();
                      }
                      return _isLoading == false
                          ? CustomButton(
                              onTap: _submit,
                              hasVibration: true,
                              title: tr('confirm_pay'),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
          ],
        ),
        if (_isLoading) AppProgressBar(),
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
        backgroundColor: ColorsManager.scaffoldBackgroundColor,
        title: Text(
          '${tr('payment_ways')} ${environment == MFEnvironment.TEST ? '(test)' : ''}',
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
