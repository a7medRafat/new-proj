import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';
import 'package:jai/models/cart_counts_model.dart';
import 'package:jai/models/cart_model.dart';
import 'package:jai/models/coupon_model.dart';
import 'package:jai/models/user_model.dart';

import 'cart_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartStates> {
  CartCubit() : super(CartInitState());

  final _api = DioHelper.instance;

  static CartCubit get(context) => BlocProvider.of(context);

  CartCountsModel? cartCounts;
  CartModel? cart;
  CouponModel? appliedCoupon = CouponModel();
  String? couponValidation;

  Future<void> addToCart({
    required int branchId,
    required int mealId,
    num quantity = 1,
    int? sizeId,
    List<AddMealToCartParams>? extras,
    List<AddMealToCartParams>? orderTogethers,
    String? notes,
  }) async {
    emit(AddToCartLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addToCart,
      body: {
        'branch_id': branchId,
        'meal_id': mealId,
        'quantity': quantity,
        'size_id': sizeId,
        'note': notes,
        'extras': extras?.map((extra) => extra.toJson()).toList(),
        'order_together': orderTogethers
            ?.map((orderTogether) => orderTogether.toJson())
            .toList(),
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(AddToCartSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(
            AddToCartErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddToCartErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(AddToCartErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddToCartErrorState('${data['message']}'));
        } else {
          emit(AddToCartErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddToCartErrorState(e.toString()));
    });
  }

  Future<void> updateCartItem(
      {required int itemId, required num quantity}) async {
    emit(UpdateCartItemLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      '${ApiNames.updateCartItem}/$itemId',
      body: {'quantity': quantity},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(UpdateCartItemSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(UpdateCartItemErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(UpdateCartItemErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(UpdateCartItemErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(UpdateCartItemErrorState('${data['message']}'));
        } else {
          emit(UpdateCartItemErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(UpdateCartItemErrorState(e.toString()));
    });
  }

  Future<void> deleteCartItem({required int itemId}) async {
    emit(DeleteCartItemLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.deleteCartItem,
      body: {'details_id': itemId},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(DeleteCartItemSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(DeleteCartItemErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteCartItemErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(DeleteCartItemErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteCartItemErrorState('${data['message']}'));
        } else {
          emit(DeleteCartItemErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(DeleteCartItemErrorState(e.toString()));
    });
  }

  Future<void> updateDeliveryType(
      {required int deliveryType, int? carId}) async {
    emit(UpdateDeliveryTypeLoadingState());
    final token = await UserModel.getToken;

    // appliedCoupon = null;
    await _api
        .postData(
      ApiNames.updateDeliveryType,
      body: {
        'cart_id': cart?.id,
        'delivery_type': deliveryType,
        'car_id': carId,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        // cart = CartModel.fromJson(data['data']);
        // appliedCoupon = CouponModel.fromJson(data['data']);
        emit(UpdateDeliveryTypeSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        // appliedCoupon = null;
        emit(UpdateDeliveryTypeErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        // appliedCoupon = null;
        emit(UpdateDeliveryTypeErrorState(data['message']));
      } else if (value.statusCode == 442) {
        // appliedCoupon = null;
        emit(UpdateDeliveryTypeErrorState(data['message']));
      } else {
        // appliedCoupon = null;
        if (data['message'] != null) {
          emit(UpdateDeliveryTypeErrorState('${data['message']}'));
        } else {
          emit(UpdateDeliveryTypeErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      // appliedCoupon = null;
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(UpdateDeliveryTypeErrorState(e.toString()));
    });
  }

  Future<void> applyCoupon({required String coupon}) async {
    emit(ApplyCouponLoadingState());
    final token = await UserModel.getToken;

    // appliedCoupon = null;
    await _api
        .postData(
      ApiNames.applyCoupon,
      body: {
        'coupon': coupon,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cart = CartModel.fromJson(data['data']);
        // appliedCoupon = CouponModel.fromJson(data['data']);
        emit(ApplyCouponSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        appliedCoupon = CouponModel();
        emit(ApplyCouponErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        appliedCoupon = CouponModel();
        emit(ApplyCouponErrorState(data['message']));
      } else if (value.statusCode == 442) {
        appliedCoupon = CouponModel();
        emit(ApplyCouponErrorState(data['message']));
      } else {
        appliedCoupon = CouponModel();
        if (data['message'] != null) {
          emit(ApplyCouponErrorState('${data['message']}'));
        } else {
          emit(ApplyCouponErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      appliedCoupon = CouponModel();
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(ApplyCouponErrorState(e.toString()));
    });
  }

  Future<void> deleteCoupon() async {
    emit(DeleteCouponLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.deleteCoupon,
      body: {'id': appliedCoupon?.id},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        appliedCoupon = CouponModel();
        cart = CartModel.fromJson(data['data']);

        emit(DeleteCouponSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(DeleteCouponErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteCouponErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(DeleteCouponErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteCouponErrorState('${data['message']}'));
        } else {
          emit(DeleteCouponErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(DeleteCouponErrorState(e.toString()));
    });
  }

  Future<void> checkCoupon({required String coupon}) async {
    emit(CheckCouponLoadingState());
    final token = await UserModel.getToken;
    couponValidation = null;
    appliedCoupon = CouponModel();
    await _api
        .getData(
      ApiNames.checkCoupon,
      query: {
        'code': coupon,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        appliedCoupon = CouponModel.fromJson(data['data']);

        applyCoupon(coupon: appliedCoupon!.code!);
        emit(CheckCouponSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        appliedCoupon = null;
        emit(CheckCouponErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        appliedCoupon = null;
        emit(CheckCouponErrorState(data['message']));
      } else if (value.statusCode == 442) {
        appliedCoupon = null;
        emit(CheckCouponErrorState(data['message']));
      } else {
        appliedCoupon = null;
        if (data['message'] != null) {
          couponValidation = data['message'];
          emit(CheckCouponErrorState('${data['message']}'));
        } else {
          emit(CheckCouponErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      appliedCoupon = null;
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(CheckCouponErrorState(e.toString()));
    });
  }

  Future<void> getCartCounts({bool withoutReload = false}) async {
    if (!withoutReload) emit(GetCartCountsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.getCartCounts,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cartCounts = CartCountsModel.fromJson(data['data']);

        emit(GetCartCountsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetCartCountsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetCartCountsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetCartCountsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetCartCountsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetCartCountsErrorState('${data['message']}'));
        } else {
          emit(GetCartCountsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetCartCountsErrorState(e.toString()));
    });
  }

  Future<void> getCart({bool withoutReload = false}) async {
    if (!withoutReload) emit(GetCartLoadingState());
    final token = await UserModel.getToken;
    if (!withoutReload) cart = null;

    await _api
        .getData(
      ApiNames.getCart,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (data['data'] != null) {
          cart = CartModel.fromJson(data['data']);

          appliedCoupon = cart?.coupon ?? CouponModel();
        } else {
          cart = null;
        }
        emit(GetCartSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetCartErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetCartErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetCartErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetCartErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetCartErrorState('${data['message']}'));
        } else {
          emit(GetCartErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetCartErrorState(e.toString()));
    });
  }
}
