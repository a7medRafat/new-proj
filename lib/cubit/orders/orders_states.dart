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
