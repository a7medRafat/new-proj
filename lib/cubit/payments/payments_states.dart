abstract class PaymentsStates {}

class PaymentsInitState extends PaymentsStates {}

class ApplyPaymentSuccessState extends PaymentsStates {
  ApplyPaymentSuccessState({required this.message});
  String message;
}

class ApplyPaymentErrorState extends PaymentsStates {
  ApplyPaymentErrorState(this.message, {this.statusCode});
  String message;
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
  GetPaymentErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetPaymentLoadingState extends PaymentsStates {}
