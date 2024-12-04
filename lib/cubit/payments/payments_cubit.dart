// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:jai/core/service/dio_helper.dart';
// import 'package:jai/core/utils/app_constants.dart';
// import 'package:jai/models/user_model.dart';
// // import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// import 'payments_states.dart';
//
// export 'package:flutter_bloc/flutter_bloc.dart';
//
// class PaymentsCubit extends Cubit<PaymentsStates> {
//   PaymentsCubit() : super(PaymentsInitState());
//
//   // late MFCardPaymentView mfCardView;
//   // late String sessionId;
//   //
//   // MFCardViewStyle cardViewStyle() {
//   //   MFCardViewStyle cardViewStyle = MFCardViewStyle();
//   //   cardViewStyle.cardHeight = 200;
//   //   cardViewStyle.hideCardIcons = false;
//   //   cardViewStyle.input?.inputMargin = 5;
//   //   cardViewStyle.label?.display = true;
//   //   cardViewStyle.input?.fontFamily = MFFontFamily.Monaco;
//   //   cardViewStyle.label?.fontWeight = MFFontWeight.Heavy;
//   //   return cardViewStyle;
//   // }
//   //
//   // initiateSession() async {
//   //   emit(ApplyPaymentPendingState());
//   //   MFInitiateSessionRequest initiateSessionRequest =
//   //       MFInitiateSessionRequest();
//   //   await MFSDK
//   //       .initiateSession(initiateSessionRequest, (bin) {
//   //         debugPrint('hohohoho ${bin.toString()}');
//   //       })
//   //       .then((value) => {
//   //             // loadEmbeddedPayment(value),
//   //             sessionId = value.sessionId,
//   //             debugPrint('kokokokok ${value.toString()}'),
//   //           })
//   //       .catchError(
//   //           (error) => {debugPrint('eroooooor ${error?.message ?? ''}')});
//   //   emit(ApplyPaymentDoneState());
//   // }
//   //
//   // pay() async {
//   //   var executePaymentRequest = MFExecutePaymentRequest(invoiceValue: 10);
//   //   executePaymentRequest.sessionId = sessionId;
//   //
//   //   await mfCardView
//   //       .pay(executePaymentRequest, MFLanguage.ENGLISH, (invoiceId) {
//   //         debugPrint(invoiceId);
//   //       })
//   //       .then((value) => log(value.toString()))
//   //       .catchError((error) => {log(error.message)});
//   // }
//
//   // executeDirectPayment({
//   //   required int paymentMethodId,
//   //   required double amount,
//   //   required String cardHolderName,
//   //   required String cardNumber,
//   //   required String expiryMonth,
//   //   required String expiryYear,
//   //   required String securityCode,
//   // }) async {
//   //   var executePaymentRequest = MFExecutePaymentRequest(invoiceValue: amount);
//   //   executePaymentRequest.paymentMethodId = paymentMethodId;
//   //   var mfCardRequest = MFCard(
//   //     cardHolderName: cardHolderName,
//   //     number: cardNumber,
//   //     expiryMonth: expiryMonth,
//   //     expiryYear: expiryYear,
//   //     securityCode: securityCode,
//   //   );
//   //
//   //   var directPaymentRequest = MFDirectPaymentRequest(
//   //     executePaymentRequest: executePaymentRequest,
//   //     token: null,
//   //     card: mfCardRequest,
//   //     bypass3DS: false,
//   //   );
//   //
//   //   await MFSDK
//   //       .executeDirectPayment(directPaymentRequest, MFLanguage.ENGLISH,
//   //           (invoiceId) {
//   //         debugPrint(invoiceId);
//   //       })
//   //       .then((MFDirectPaymentResponse value) =>
//   //           debugPrint('theeeeen ' + value.toString()))
//   //       .catchError((error) => {debugPrint('erooooor ' + error.message)});
//   // }
//
//   final _api = MoyasarDioHelper.instance;
//
//   static PaymentsCubit get(context) => BlocProvider.of(context);
//
//   String? lastPaymentId;
//
//   Future<void> applyPayment({
//     num? amount,
//     String? description,
//     String? callbackUrl,
//     String? type,
//     String? name,
//     String? cardNumber,
//     String? cvv,
//     num? month,
//     num? year,
//   }) async {
//     emit(ApplyPaymentLoadingState());
//
//     await _api.postData(
//       ApiNames.payment,
//       body: {
//         // 'amount': amount,
//         // 'currency': 'SAR',
//         // 'description': description,
//         // 'callback_url': Connection.baseURL,
//         // 'source': {
//         //   'type': type,
//         //   'name': name,
//         //   'number': cardNumber,
//         //   'cvc': cvv,
//         //   'month': month,
//         //   'year': year
//         // }
//         "amount": amount,
//         "currency": "SAR",
//         "description": "Payment for order #",
//         "callback_url": "https://example.com/thankyou",
//         "source": {
//           "type": "creditcard",
//           "name": "Mohammed Ali",
//           "number": "4201320111111010",
//           "cvc": 123,
//           "month": 12,
//           "year": 26
//         }
//       },
//     ).then((value) async {
//       final data = value.data;
//
//       if (value.statusCode == 201) {
//         lastPaymentId = data['id'];
//         debugPrint(
//             'lokokokok ${data['source']['transaction_url']} $lastPaymentId ${Uri.parse(data['source']['transaction_url'])}');
//         await launchUrl(Uri.parse(data['source']['transaction_url']),
//             mode: LaunchMode.inAppWebView);
//         emit(ApplyPaymentSuccessState(message: data['message'] ?? ""));
//       } else if (value.statusCode == 401) {
//         UserModel.removeUserData();
//         emit(ApplyPaymentErrorState(data['message'],
//             statusCode: value.statusCode));
//       } else if (value.statusCode == 404) {
//         emit(ApplyPaymentErrorState(data['message']));
//       } else if (value.statusCode == 442) {
//         emit(ApplyPaymentErrorState(data['message']));
//       } else {
//         if (data['message'] != null) {
//           emit(ApplyPaymentErrorState('${data['message']}'));
//         } else {
//           emit(ApplyPaymentErrorState(tr('server_error')));
//         }
//       }
//     }).catchError((e, s) {
//       debugPrint(e.toString());
//       debugPrint(s.toString());
//       emit(ApplyPaymentErrorState(e.toString()));
//     });
//   }
//
//   Future<void> getPayment() async {
//     if (lastPaymentId == null) return;
//     emit(GetPaymentLoadingState());
//
//     await _api
//         .getData('${ApiNames.payment}/$lastPaymentId')
//         .then((value) async {
//       final data = value.data;
//
//       if (value.statusCode == 200 && data['status'] == 'paid') {
//         emit(GetPaymentSuccessState(message: data['message'] ?? ""));
//       } else if (value.statusCode == 200 && data['status'] == 'initiated') {
//         emit(ApplyPaymentPendingState());
//       } else if (value.statusCode == 401) {
//         UserModel.removeUserData();
//         emit(GetPaymentErrorState(data['message'],
//             statusCode: value.statusCode));
//       } else if (value.statusCode == 404) {
//         emit(GetPaymentErrorState(data['message']));
//       } else if (value.statusCode == 442) {
//         emit(GetPaymentErrorState(data['message']));
//       } else {
//         if (data['message'] != null) {
//           emit(GetPaymentErrorState('${data['message']}'));
//         } else {
//           emit(GetPaymentErrorState(tr('server_error')));
//         }
//       }
//     }).catchError((e, s) {
//       debugPrint(e.toString());
//       debugPrint(s.toString());
//       emit(GetPaymentErrorState(e.toString()));
//     });
//   }
// }
