abstract class CartStates {}

class CartInitState extends CartStates {}

class AddToCartSuccessState extends CartStates {
  AddToCartSuccessState({required this.message});
  String message;
}

class AddToCartErrorState extends CartStates {
  AddToCartErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class AddToCartLoadingState extends CartStates {}

class GetCartCountsSuccessState extends CartStates {
  GetCartCountsSuccessState({required this.message});
  String message;
}

class GetCartCountsErrorState extends CartStates {
  GetCartCountsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetCartCountsLoadingState extends CartStates {}
