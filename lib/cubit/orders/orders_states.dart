abstract class OrdersStates {}

class OrdersInitState extends OrdersStates {}

class ApplyOrderSuccessState extends OrdersStates {
  ApplyOrderSuccessState({required this.message, required this.skipPayment});
  String message;
  bool skipPayment;
}

class ApplyOrderErrorState extends OrdersStates {
  ApplyOrderErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class ApplyOrderLoadingState extends OrdersStates {}

class GetOrdersSuccessState extends OrdersStates {
  GetOrdersSuccessState({required this.message});
  String message;
}

class GetOrdersErrorState extends OrdersStates {
  GetOrdersErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetOrdersLoadingState extends OrdersStates {}

class GetOrderDetailsSuccessState extends OrdersStates {
  GetOrderDetailsSuccessState({required this.message});
  String message;
}

class GetOrderDetailsErrorState extends OrdersStates {
  GetOrderDetailsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetOrderDetailsLoadingState extends OrdersStates {}

class CancelOrderSuccessState extends OrdersStates {
  CancelOrderSuccessState({required this.message});
  String message;
}

class CancelOrderErrorState extends OrdersStates {
  CancelOrderErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class CancelOrderLoadingState extends OrdersStates {}

class ConfirmArrivalSuccessState extends OrdersStates {
  ConfirmArrivalSuccessState({required this.message});
  String message;
}

class ConfirmArrivalErrorState extends OrdersStates {
  ConfirmArrivalErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class ConfirmArrivalLoadingState extends OrdersStates {}
