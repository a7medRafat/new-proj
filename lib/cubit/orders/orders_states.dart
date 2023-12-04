abstract class OrdersStates {}

class CartInitState extends OrdersStates {}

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
