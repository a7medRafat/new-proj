import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/const.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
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
  final SupplierModel? supplierDetails;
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

  int _counter = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initiateMyFatoorah();
    _setTimer();
  }

  _initiateMyFatoorah() async {
    _isLoading = true;
    setState(() {});
    await MFSDK.init(
        myFatoorahApiToken, MFCountry.SAUDIARABIA, MFEnvironment.TEST);

    await initiateSession();
    _isLoading = false;
    setState(() {});
  }

  _setTimer() {
    _timer?.cancel();
    _counter = 5;
    if (mounted) setState(() {});

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_counter > 0) {
        _counter--;
      } else if (_counter == 0) {
        // final PaymentsCubit paymentsCubit = PaymentsCubit.get(context);
        // paymentsCubit.getPayment();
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
  // debugPrint(_date);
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

  bool _isLoading = false;
  // late MFCardPaymentView mfCardView;
  late String sessionId;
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

  _submit() async {
    var executePaymentRequest = MFExecutePaymentRequest(
      invoiceValue: widget.total,
      sessionId: sessionId,
      // suppliers: [
      //   MFSupplier(
      //       supplierCode: 4074 ?? widget.supplierDetails?.id,
      //       supplierName: "Anss" ?? widget.supplierDetails?.name),
      // ],
    );

    debugPrint(
        'sadjaskdahsj ${executePaymentRequest.suppliers?.first.supplierName}');

    // final savedTokenRequest = MFPaymentWithSavedTokenRequest(
    //     executePaymentRequest: executePaymentRequest,
    //     securityCode: '123',
    //     token: 'Token010523577832');
    //
    // await MFSDK.executePaymentWithSavedToken(
    //     savedTokenRequest, MFLanguage.ENGLISH, (invoiceId) => null);
    await widget.mfCardView!.pay(
        executePaymentRequest,
        context.locale.languageCode == 'en'
            ? MFLanguage.ENGLISH
            : MFLanguage.ARABIC, (invoiceId) {
      debugPrint('kokowawa $invoiceId');
    }).then((value) {
      debugPrint(
          'asdasdasdas ${value.invoiceId} ${value.invoiceValue} ${value.invoiceTransactions?.first.paymentId}');
      if (widget.isReservation) {
        widget.submitReservation!(value.invoiceId?.toString() ?? '',
            value.invoiceTransactions?.first.paymentId ?? '');
      } else {
        OrdersCubit cubit = OrdersCubit.get(context);
        if (widget.reorder) {
          cubit.reorder(
            widget.id!,
            value.invoiceId?.toString() ?? '',
            value.invoiceTransactions?.first.paymentId ?? '',
          );
        } else {
          cubit.applyOrder(
            invoiceId: value.invoiceId?.toString() ?? '',
            paymentId: value.invoiceTransactions?.first.paymentId ?? '',
          );
        }
      }
    }).catchError((error) {
      showCustomSnackBar(error.message, context, isError: true, isToast: true);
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
  //         debugPrint('hohohoho ${bin.toString()}');
  //       })
  //       .then((value) => {
  //             // loadEmbeddedPayment(value),
  //             sessionId = value.sessionId,
  //             setState(() {}),
  //             debugPrint('kokokokok ${value.toString()}'),
  //           })
  //       .catchError(
  //           (error) => {debugPrint('eroooooor ${error?.message ?? ''}')});
  // }

  initiateSession() async {
    final cubit = AuthCubit.get(context);
    debugPrint('lelolelolelo ${cubit.currentUser?.id}');
    MFInitiateSessionRequest initiateSessionRequest = MFInitiateSessionRequest(
      saveToken: true,
      customerIdentifier: // 'First-Payment',
          cubit.currentUser?.id.toString(), // //
    );

    await MFSDK
        .initiateSession(initiateSessionRequest, (bin) {
          debugPrint('hohohoho ${bin.toString()}');
        })
        .then((value) => {
              // loadEmbeddedPayment(value),
              sessionId = value.sessionId,
              debugPrint(
                  'kokokokok ${value.customerTokens?.first.cardBrand.toString()}'),
            })
        .catchError((error) => {
              showCustomSnackBar(error?.message ?? '', context,
                  isError: true, isToast: true),
            });
  }

  // loadEmbeddedPayment(MFInitiateSessionResponse session) {
  //   debugPrint(
  //       'sesionnnnn ${session.customerTokens} ${session.sessionId} ${session.countryCode}');
  //   loadCardView(session);
  // }
  //
  // loadCardView(MFInitiateSessionResponse session) {
  //   widget.mfCardView!.load(session, (bin) {
  //     debugPrint('binnnnnnn ${bin.toString()}');
  //   });
  // }

  Widget embeddedCardView() {
    // setState(() {});
    // debugPrint('kokokokkoasdak ${mfCardView.cardViewStyle?.cardHeight}');
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              // Container(
              //   height: 200,
              //   width: 200,
              //   color: Colors.redAccent,
              // ),
              // DottedBorder(
              //   borderType: BorderType.RRect,
              //   dashPattern: const [8],
              //   color: Theme.of(context).primaryColor.withOpacity(0.2),
              //   radius: const Radius.circular(10),
              //   child: Container(
              //     padding: const EdgeInsets.all(16),
              //     decoration: BoxDecoration(
              //       borderRadius: BorderRadius.circular(10),
              //       color: Theme.of(context).cardColor,
              //     ),
              //     child: Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text(
              //           tr('my_cards'),
              //           style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              //               fontSize: Dimensions.FONT_SIZE_DEFAULT,
              //               fontWeight: FontWeight.w700),
              //         ),
              //         16.ph,
              //         if (_creditCards.isEmpty)
              //           Center(
              //             child: Text(
              //               tr('no_cards'),
              //               style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              //                   fontSize: Dimensions.FONT_SIZE_DEFAULT,
              //                   fontWeight: FontWeight.w400),
              //             ),
              //           )
              //         else
              //           SlidableAutoCloseBehavior(
              //             child: Column(
              //               children: _creditCards
              //                   .map((creditCard) => creditCard)
              //                   .toList(),
              //             ),
              //           ),
              //       ],
              //     ),
              //   ),
              // ),
              // 20.ph,
              SizedBox(
                height: 600,
                width: double.maxFinite,
                child: widget.mfCardView,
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
                            child: Platform.isAndroid
                                ? const CircularProgressIndicator()
                                : const CupertinoActivityIndicator(),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: CustomButton(
                            onTap: _submit,
                            hasVibration: true,
                            title: tr('confirm_pay'),
                          ),
                        );
                      },
                    ),
              20.ph,
              // BlocConsumer<PaymentsCubit, PaymentsStates>(
              //   listener: (context, state) async {
              //     if (state is ApplyPaymentErrorState) {
              //       showCustomSnackBar(state.error, context,
              //           isError: true, isToast: true);
              //     }
              //     // else if (state is ApplyPaymentSuccessState) {
              //     //   final PaymentsCubit paymentsCubit =
              //     //       PaymentsCubit.get(context);
              //     //   paymentsCubit.getPayment();
              //     // }
              //     // else if (state is ApplyPaymentPendingState ||
              //     //     _counter == 0) {
              //     //   debugPrint('kokokokokokokok ');
              //     //
              //     //   if (_counter == 0) {
              //     //     final PaymentsCubit paymentsCubit =
              //     //         PaymentsCubit.get(context);
              //     //     paymentsCubit.getPayment();
              //     //     _setTimer();
              //     //     setState(() {});
              //     //   }
              //     // }
              //     // else if (state is ApplyPaymentSuccessState) {
              //     //   final PaymentsCubit paymentsCubit =
              //     //       PaymentsCubit.get(context);
              //     //   paymentsCubit.getPayment();
              //     // }
              //     else if (state is GetPaymentSuccessState) {
              //       final OrdersCubit cubit = OrdersCubit.get(context);
              //       final PaymentsCubit paymentsCubit =
              //           PaymentsCubit.get(context);
              //       await closeInAppWebView();
              //
              //       if (widget.isReservation) {
              //         widget.submitReservation!();
              //       } else {
              //         if (widget.reorder) {
              //           await cubit.reorder(widget.id!);
              //         } else {
              //           await cubit.applyOrder();
              //         }
              //       }
              //       paymentsCubit.lastPaymentId = null;
              //     } else if (state is GetPaymentErrorState) {
              //       final PaymentsCubit cubit = PaymentsCubit.get(context);
              //       cubit.lastPaymentId = null;
              //
              //       showCustomSnackBar(tr('payment_failed'), context,
              //           isError: true, isToast: true);
              //       await closeInAppWebView();
              //     }
              //   },
              //   builder: (context, state) {
              //     if (state is ApplyPaymentLoadingState) {
              //       return Center(
              //         child: Platform.isAndroid
              //             ? const CircularProgressIndicator()
              //             : const CupertinoActivityIndicator(),
              //       );
              //     }
              //     return ;
              //   },
              // ),
            ],
          ),
        ),
        if (_isLoading)
          Center(
            child: Platform.isAndroid
                ? const CircularProgressIndicator()
                : const CupertinoActivityIndicator(),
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
          BlocBuilder<NotificationsCubit, NotificationsStates>(
              builder: (context, state) {
            final NotificationsCubit notificationsCubit =
                NotificationsCubit.get(context);
            return InkWell(
                onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                        builder: (_) => const NotificationsScreen())),
                child: SvgPicture.asset((notificationsCubit.unreadMessages
                        ? 'notifications'
                        : 'bell-notification')
                    .toSvg));
          }),
          8.pw,
        ],
      ),
      // body: MyFatoorah(
      //   onResult: (response) {
      //     debugPrint('kokokokoko ${response.status}');
      //   },
      //   // afterPaymentBehaviour: AfterPaymentBehaviour.AfterCallbackExecution,
      //   request: MyfatoorahRequest.test(
      //     currencyIso: Country.SaudiArabia,
      //     successUrl: 'https://www.facebook.com',
      //     errorUrl: 'https://www.google.com',
      //     invoiceAmount: 10,
      //     language: context.locale.languageCode == 'ar'
      //         ? ApiLanguage.Arabic
      //         : ApiLanguage.English,
      //     token: myFatoorahApiToken,
      //   ),
      // ),
      body: embeddedCardView(),
      // body: LayoutBuilder(
      //   builder: (context, constraints) {
      //     return SingleChildScrollView(
      //       physics: const BouncingScrollPhysics(),
      //       child: ConstrainedBox(
      //         constraints: BoxConstraints(
      //             minWidth: constraints.maxWidth,
      //             minHeight: constraints.maxHeight),
      //         child: Padding(
      //           padding:
      //               const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      //           child: Form(
      //             key: _formKey,
      //             autovalidateMode: _autoValidate
      //                 ? AutovalidateMode.always
      //                 : AutovalidateMode.disabled,
      //             child: Column(
      //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //               children: [
      //                 Column(
      //                   crossAxisAlignment: CrossAxisAlignment.start,
      //                   children: [
      //                     DottedBorder(
      //                       borderType: BorderType.RRect,
      //                       dashPattern: const [8],
      //                       color:
      //                           Theme.of(context).primaryColor.withOpacity(0.2),
      //                       radius: const Radius.circular(10),
      //                       child: Container(
      //                         padding: const EdgeInsets.all(16),
      //                         decoration: BoxDecoration(
      //                           borderRadius: BorderRadius.circular(10),
      //                           color: Theme.of(context).cardColor,
      //                         ),
      //                         child: Column(
      //                           crossAxisAlignment: CrossAxisAlignment.start,
      //                           children: [
      //                             Text(
      //                               tr('my_cards'),
      //                               style: Theme.of(context)
      //                                   .textTheme
      //                                   .bodyLarge
      //                                   ?.copyWith(
      //                                       fontSize:
      //                                           Dimensions.FONT_SIZE_DEFAULT,
      //                                       fontWeight: FontWeight.w700),
      //                             ),
      //                             16.ph,
      //                             if (_creditCards.isEmpty)
      //                               Center(
      //                                 child: Text(
      //                                   tr('no_cards'),
      //                                   style: Theme.of(context)
      //                                       .textTheme
      //                                       .bodyLarge
      //                                       ?.copyWith(
      //                                           fontSize: Dimensions
      //                                               .FONT_SIZE_DEFAULT,
      //                                           fontWeight: FontWeight.w400),
      //                                 ),
      //                               )
      //                             else
      //                               SlidableAutoCloseBehavior(
      //                                 child: Column(
      //                                   children: _creditCards
      //                                       .map((creditCard) => creditCard)
      //                                       .toList(),
      //                                 ),
      //                               ),
      //                           ],
      //                         ),
      //                       ),
      //                     ),
      //                     Row(
      //                       mainAxisSize: MainAxisSize.min,
      //                       children: [
      //                         TextButton(
      //                           onPressed: () => Navigator.push(
      //                               context,
      //                               CupertinoPageRoute(
      //                                   builder: (_) =>
      //                                       const AddNewCardScreen())),
      //                           child: Row(
      //                             children: [
      //                               Icon(Icons.add,
      //                                   color: Theme.of(context)
      //                                       .colorScheme
      //                                       .secondary),
      //                               4.pw,
      //                               Text(
      //                                 tr('add_new_card'),
      //                                 style: Theme.of(context)
      //                                     .textTheme
      //                                     .bodySmall
      //                                     ?.copyWith(
      //                                         fontSize:
      //                                             Dimensions.FONT_SIZE_DEFAULT,
      //                                         fontWeight: FontWeight.w700),
      //                               ),
      //                             ],
      //                           ),
      //                         ),
      //                       ],
      //                     ),
      //                     if (_selectedCard == null)
      //                       PaymentForm(
      //                         onCardHolderNameSaved: (value) =>
      //                             _cardHolderName = value,
      //                         onCardNumbersSaved: (value) =>
      //                             _cardNumber = value,
      //                         onExpiryDateSaved: (value) => _date = value,
      //                         onCCVSaved: (value) => _ccv = value,
      //                         onSaveCard: (value) {
      //                           _saveCard = value;
      //                           setState(() {});
      //                         },
      //                         onPayMethodSelected: (value) =>
      //                             _selectedPayMethod = value,
      //                       ),
      //                     24.ph,
      //                   ],
      //                 ),
      //                 BlocConsumer<PaymentsCubit, PaymentsStates>(
      //                   listener: (context, state) async {
      //                     if (state is ApplyPaymentErrorState) {
      //                       showCustomSnackBar(state.error, context,
      //                           isError: true, isToast: true);
      //                     } else if (state is ApplyPaymentSuccessState) {
      //                       final PaymentsCubit paymentsCubit =
      //                           PaymentsCubit.get(context);
      //                       paymentsCubit.getPayment();
      //                     }
      //                     // else if (state is ApplyPaymentPendingState ||
      //                     //     _counter == 0) {
      //                     //   debugPrint('kokokokokokokok ');
      //                     //
      //                     //   if (_counter == 0) {
      //                     //     final PaymentsCubit paymentsCubit =
      //                     //         PaymentsCubit.get(context);
      //                     //     paymentsCubit.getPayment();
      //                     //     _setTimer();
      //                     //     setState(() {});
      //                     //   }
      //                     // }
      //                     // else if (state is ApplyPaymentSuccessState) {
      //                     //   final PaymentsCubit paymentsCubit =
      //                     //       PaymentsCubit.get(context);
      //                     //   paymentsCubit.getPayment();
      //                     // }
      //                     else if (state is GetPaymentSuccessState) {
      //                       final OrdersCubit cubit = OrdersCubit.get(context);
      //                       final PaymentsCubit paymentsCubit =
      //                           PaymentsCubit.get(context);
      //                       await closeInAppWebView();
      //
      //                       if (widget.isReservation) {
      //                         widget.submitReservation!();
      //                       } else {
      //                         if (widget.reorder) {
      //                           await cubit.reorder(widget.id!);
      //                         } else {
      //                           await cubit.applyOrder();
      //                         }
      //                       }
      //                       paymentsCubit.lastPaymentId = null;
      //                     } else if (state is GetPaymentErrorState) {
      //                       final PaymentsCubit cubit =
      //                           PaymentsCubit.get(context);
      //                       cubit.lastPaymentId = null;
      //
      //                       showCustomSnackBar(tr('payment_failed'), context,
      //                           isError: true, isToast: true);
      //                       await closeInAppWebView();
      //                     }
      //                   },
      //                   builder: (context, state) {
      //                     if (state is ApplyPaymentLoadingState) {
      //                       return Center(
      //                         child: Platform.isAndroid
      //                             ? const CircularProgressIndicator()
      //                             : const CupertinoActivityIndicator(),
      //                       );
      //                     }
      //                     return widget.isReservation
      //                         ? BlocConsumer<ReservationsCubit,
      //                             ReservationsStates>(
      //                             listener: (context, state) async {
      //                               if (state is AddReservationErrorState) {
      //                                 showCustomSnackBar(state.error, context,
      //                                     isError: true, isToast: true);
      //                                 if (state.statusCode == 401) {
      //                                   Navigator.pushAndRemoveUntil(
      //                                       context,
      //                                       CupertinoPageRoute(
      //                                           builder: (_) =>
      //                                               const LoginScreen()),
      //                                       (route) => false);
      //                                 }
      //                               } else if (state
      //                                   is AddReservationSuccessState) {
      //                                 Navigator.push(
      //                                     context,
      //                                     CupertinoPageRoute(
      //                                         builder: (_) =>
      //                                             SuccessfullyOrderedScreen(
      //                                               isReservation:
      //                                                   widget.isReservation,
      //                                               members: widget.members,
      //                                             )));
      //                               }
      //                             },
      //                             builder: (context, state) {
      //                               if (state is AddReservationLoadingState) {
      //                                 return Center(
      //                                   child: Platform.isAndroid
      //                                       ? const CircularProgressIndicator()
      //                                       : const CupertinoActivityIndicator(),
      //                                 );
      //                               }
      //                               return CustomButton(
      //                                 onTap: _submit,
      //                                 hasVibration: true,
      //                                 title: tr('confirm_pay'),
      //                               );
      //                             },
      //                           )
      //                         : BlocConsumer<OrdersCubit, OrdersStates>(
      //                             listener: (context, state) async {
      //                               if (state is ApplyOrderErrorState) {
      //                                 showCustomSnackBar(state.error, context,
      //                                     isError: true, isToast: true);
      //                                 if (state.statusCode == 401) {
      //                                   Navigator.pushAndRemoveUntil(
      //                                       context,
      //                                       CupertinoPageRoute(
      //                                           builder: (_) =>
      //                                               const LoginScreen()),
      //                                       (route) => false);
      //                                 }
      //                               } else if (state
      //                                   is ApplyOrderSuccessState) {
      //                                 Navigator.push(
      //                                     context,
      //                                     CupertinoPageRoute(
      //                                         builder: (_) =>
      //                                             const SuccessfullyOrderedScreen()));
      //                               }
      //                             },
      //                             builder: (context, state) {
      //                               if (state is ApplyOrderLoadingState) {
      //                                 return Center(
      //                                   child: Platform.isAndroid
      //                                       ? const CircularProgressIndicator()
      //                                       : const CupertinoActivityIndicator(),
      //                                 );
      //                               }
      //                               return CustomButton(
      //                                 onTap: _submit,
      //                                 hasVibration: true,
      //                                 title: tr('confirm_pay'),
      //                               );
      //                             },
      //                           );
      //                   },
      //                 ),
      //               ],
      //             ),
      //           ),
      //         ),
      //       ),
      //     );
      //   },
      // ),
    );
  }
}
