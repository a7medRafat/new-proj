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

class UpdateCartItemSuccessState extends CartStates {
  UpdateCartItemSuccessState({required this.message});
  String message;
}

class UpdateCartItemErrorState extends CartStates {
  UpdateCartItemErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class UpdateCartItemLoadingState extends CartStates {}

class DeleteCartItemSuccessState extends CartStates {
  DeleteCartItemSuccessState({required this.message});
  String message;
}

class DeleteCartItemErrorState extends CartStates {
  DeleteCartItemErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class DeleteCartItemLoadingState extends CartStates {}

class ApplyCouponSuccessState extends CartStates {
  ApplyCouponSuccessState({required this.message});
  String message;
}

class ApplyCouponErrorState extends CartStates {
  ApplyCouponErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class ApplyCouponLoadingState extends CartStates {}

class DeleteCouponSuccessState extends CartStates {
  DeleteCouponSuccessState({required this.message});
  String message;
}

class DeleteCouponErrorState extends CartStates {
  DeleteCouponErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class DeleteCouponLoadingState extends CartStates {}

class UpdateDeliveryTypeSuccessState extends CartStates {
  UpdateDeliveryTypeSuccessState({required this.message});
  String message;
}

class UpdateDeliveryTypeErrorState extends CartStates {
  UpdateDeliveryTypeErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class UpdateDeliveryTypeLoadingState extends CartStates {}

class CheckCouponSuccessState extends CartStates {
  CheckCouponSuccessState({required this.message});
  String message;
}

class CheckCouponErrorState extends CartStates {
  CheckCouponErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class CheckCouponLoadingState extends CartStates {}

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

class GetCartSuccessState extends CartStates {
  GetCartSuccessState({required this.message});
  String message;
}

class GetCartErrorState extends CartStates {
  GetCartErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetCartLoadingState extends CartStates {}
