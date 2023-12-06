abstract class OrdersStates {}

class OrdersInitState extends OrdersStates {}

class ApplyOrderSuccessState extends OrdersStates {
  ApplyOrderSuccessState({required this.message});
  String message;
}

class ApplyOrderErrorState extends OrdersStates {
  ApplyOrderErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class ApplyOrderLoadingState extends OrdersStates {}

class GetOrdersSuccessState extends OrdersStates {
  GetOrdersSuccessState({required this.message});
  String message;
}

class GetOrdersErrorState extends OrdersStates {
  GetOrdersErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetOrdersLoadingState extends OrdersStates {}

class GetOrderDetailsSuccessState extends OrdersStates {
  GetOrderDetailsSuccessState({required this.message});
  String message;
}

class GetOrderDetailsErrorState extends OrdersStates {
  GetOrderDetailsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetOrderDetailsLoadingState extends OrdersStates {}

class CancelOrderSuccessState extends OrdersStates {
  CancelOrderSuccessState({required this.message});
  String message;
}

class CancelOrderErrorState extends OrdersStates {
  CancelOrderErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class CancelOrderLoadingState extends OrdersStates {}

class ConfirmArrivalSuccessState extends OrdersStates {
  ConfirmArrivalSuccessState({required this.message});
  String message;
}

class ConfirmArrivalErrorState extends OrdersStates {
  ConfirmArrivalErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class ConfirmArrivalLoadingState extends OrdersStates {}
