abstract class CartStates {}

class CartInitState extends CartStates {}

class AddToCartSuccessState extends CartStates {
  AddToCartSuccessState({required this.message});
  String message;
}

class AddToCartErrorState extends CartStates {
  AddToCartErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddToCartLoadingState extends CartStates {}

class UpdateCartItemSuccessState extends CartStates {
  UpdateCartItemSuccessState({required this.message});
  String message;
}

class UpdateCartItemErrorState extends CartStates {
  UpdateCartItemErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class UpdateCartItemLoadingState extends CartStates {}

class DeleteCartItemSuccessState extends CartStates {
  DeleteCartItemSuccessState({required this.message});
  String message;
}

class DeleteCartItemErrorState extends CartStates {
  DeleteCartItemErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteCartItemLoadingState extends CartStates {}

class ApplyCouponSuccessState extends CartStates {
  ApplyCouponSuccessState({required this.message});
  String message;
}

class ApplyCouponErrorState extends CartStates {
  ApplyCouponErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class ApplyCouponLoadingState extends CartStates {}

class DeleteCouponSuccessState extends CartStates {
  DeleteCouponSuccessState({required this.message});
  String message;
}

class DeleteCouponErrorState extends CartStates {
  DeleteCouponErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteCouponLoadingState extends CartStates {}

class UpdateDeliveryTypeSuccessState extends CartStates {
  UpdateDeliveryTypeSuccessState({required this.message});
  String message;
}

class UpdateDeliveryTypeErrorState extends CartStates {
  UpdateDeliveryTypeErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class UpdateDeliveryTypeLoadingState extends CartStates {}

class CheckCouponSuccessState extends CartStates {
  CheckCouponSuccessState({required this.message});
  String message;
}

class CheckCouponErrorState extends CartStates {
  CheckCouponErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class CheckCouponLoadingState extends CartStates {}

class GetCartCountsSuccessState extends CartStates {
  GetCartCountsSuccessState({required this.message});
  String message;
}

class GetCartCountsErrorState extends CartStates {
  GetCartCountsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetCartCountsLoadingState extends CartStates {}

class GetCartSuccessState extends CartStates {
  GetCartSuccessState({required this.message});
  String message;
}

class GetCartErrorState extends CartStates {
  GetCartErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetCartLoadingState extends CartStates {}
