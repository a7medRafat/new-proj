abstract class PaymentsStates {}

class PaymentsInitState extends PaymentsStates {}

class ApplyPaymentSuccessState extends PaymentsStates {
  ApplyPaymentSuccessState({required this.message});
  String message;
}

class ApplyPaymentErrorState extends PaymentsStates {
  ApplyPaymentErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class ApplyPaymentLoadingState extends PaymentsStates {}

class ApplyPaymentPendingState extends PaymentsStates {}

class ApplyPaymentDoneState extends PaymentsStates {}

class GetPaymentSuccessState extends PaymentsStates {
  GetPaymentSuccessState({required this.message});
  String message;
}

class GetPaymentErrorState extends PaymentsStates {
  GetPaymentErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetPaymentLoadingState extends PaymentsStates {}
