import 'package:flutter/foundation.dart';
import 'package:jai/models/cart_counts_model.dart';
import 'package:jai/models/cart_model.dart';
import 'package:jai/models/coupon_model.dart';

enum CartStatus {
  initial,
  loading,
  loaded,
  error,
  deleted,
}

extension CartStatusX on CartState {
  bool get isInitial => status == CartStatus.initial;
  bool get isLoading => status == CartStatus.loading;
  bool get isLoaded => status == CartStatus.loaded;
  bool get isError => status == CartStatus.error;
  bool get isDeleted => status == CartStatus.deleted;
}

enum AddItemStatus {
  initial,
  loading,
  loaded,
  error,
}

extension AddItemStatusX on CartState {
  bool get isAddItemInitial => addItemStatus == AddItemStatus.initial;
  bool get isAddItemLoading => addItemStatus == AddItemStatus.loading;
  bool get isAddItemLoaded => addItemStatus == AddItemStatus.loaded;
  bool get isAddItemError => addItemStatus == AddItemStatus.error;
}

enum CouponStatus {
  initial,
  loading,
  loaded,
  error,
}

extension CouponStatusX on CartState {
  bool get isCouponInitial => couponStatus == CouponStatus.initial;
  bool get isCouponLoading => couponStatus == CouponStatus.loading;
  bool get isCouponLoaded => couponStatus == CouponStatus.loaded;
  bool get isCouponError => couponStatus == CouponStatus.error;
}

enum DeleteCouponStatus {
  initial,
  loading,
  loaded,
  error,
}

extension DeleteCouponStatusX on CartState {
  bool get isDeleteCouponInitial =>
      deleteCouponStatus == DeleteCouponStatus.initial;
  bool get isDeleteCouponLoading =>
      deleteCouponStatus == DeleteCouponStatus.loading;
  bool get isDeleteCouponLoaded =>
      deleteCouponStatus == DeleteCouponStatus.loaded;
  bool get isDeleteCouponError =>
      deleteCouponStatus == DeleteCouponStatus.error;
}

@immutable
class CartState {
  final CartStatus status;
  final CouponStatus? couponStatus;
  final DeleteCouponStatus? deleteCouponStatus;
  final AddItemStatus? addItemStatus;
  final CartModel? cart;
  final String? couponValidation;
  final String? errorMessage;
  final CartCountsModel? cartCounts;
  final CouponModel? appliedCoupon;
  final int? statusCode;

  const CartState({
    required this.status,
    this.addItemStatus = AddItemStatus.initial,
    this.couponStatus = CouponStatus.initial,
    this.deleteCouponStatus = DeleteCouponStatus.initial,
    this.cart,
    this.errorMessage,
    this.couponValidation,
    this.appliedCoupon,
    this.cartCounts,
    this.statusCode,
  });

  CartState copyWith({
    CartStatus? status,
    CartModel? cart,
    CouponStatus? couponStatus,
    DeleteCouponStatus? deleteCouponStatus,
    AddItemStatus? addItemStatus,
    String? errorMessage,
    String? couponValidation,
    CartCountsModel? cartCounts,
    CouponModel? appliedCoupon,
    int? statusCode,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      errorMessage: errorMessage ?? this.errorMessage,
      couponStatus: couponStatus ?? this.couponStatus,
      addItemStatus: addItemStatus ?? this.addItemStatus,
      deleteCouponStatus: deleteCouponStatus ?? this.deleteCouponStatus,
      statusCode: statusCode ?? this.statusCode,
      appliedCoupon: appliedCoupon ?? this.appliedCoupon,
      cartCounts: cartCounts ?? this.cartCounts,
      couponValidation: couponValidation ?? this.couponValidation,
    );
  }

  @override
  String toString() =>
      'cartState(status: $status,couponStatus: $couponStatus,deleteCouponStatus: $deleteCouponStatus, cart: $cart, errorMessage: $errorMessage, statusCode: $statusCode, couponValidation :$couponValidation, appliedCoupon :$appliedCoupon, cartCounts: $cartCounts)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CartState &&
        other.status == status &&
        other.couponStatus == couponStatus &&
        other.cart == cart &&
        other.errorMessage == errorMessage &&
        other.addItemStatus == addItemStatus &&
        other.statusCode == statusCode &&
        other.appliedCoupon == appliedCoupon &&
        other.cartCounts == cartCounts &&
        other.couponValidation == couponValidation;
  }

  @override
  int get hashCode =>
      status.hashCode ^
      couponStatus.hashCode ^
      addItemStatus.hashCode ^
      cart.hashCode ^
      errorMessage.hashCode ^
      couponValidation.hashCode ^
      appliedCoupon.hashCode ^
      cartCounts.hashCode ^
      statusCode.hashCode;
}
