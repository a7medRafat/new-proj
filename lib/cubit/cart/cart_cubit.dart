import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';
import 'package:jai/models/cart_counts_model.dart';
import 'package:jai/models/cart_model.dart';
import 'package:jai/models/coupon_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'cart_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(status: CartStatus.initial));

  final _api = DioHelper.instance;
  final logger = Logger();
  static CartCubit get(context) => BlocProvider.of(context);

  // CartCountsModel? cartCounts;
  // CartModel? cart;
  // CouponModel? appliedCoupon = CouponModel();
  // String? couponValidation;

  Future<void> addToCart({
    required int branchId,
    required int mealId,
    num quantity = 1,
    int? sizeId,
    List<AddMealToCartParams>? extras,
    List<AddMealToCartParams>? orderTogethers,
    String? notes,
  }) async {
    emit(state.copyWith(
      addItemStatus: AddItemStatus.loading,
      status: CartStatus.loaded,
    ));

    final token = await UserModel.getToken;

    try {
      final value = await _api.postData(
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
      );

      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(state.copyWith(
          addItemStatus: AddItemStatus.loaded,
        ));
        getCartCounts();
        // getCart(withoutReload: true);
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
          addItemStatus: AddItemStatus.error,
          errorMessage: data['message'] ?? tr('server_error'),
          statusCode: value.statusCode,
        ));
      }
    } catch (e) {
      logger.e('Error adding to cart: $e');
      emit(state.copyWith(
        addItemStatus: AddItemStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }


  Future<void> updateCart({
    required int branchId,
    required int mealId,
    num quantity = 1,
    int? sizeId,
    List<AddMealToCartParams>? extras,
    List<AddMealToCartParams>? orderTogethers,
    String? notes,
  }) async {
    emit(state.copyWith(
      addItemStatus: AddItemStatus.loading,
      status: CartStatus.loaded,
    ));

    final token = await UserModel.getToken;

    try {
      final value = await _api.putData(
        url: ApiNames.updateCart,
        data: {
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
      );

      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(state.copyWith(
          addItemStatus: AddItemStatus.loaded,
        ));
        getCartCounts();
        // getCart(withoutReload: true);
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
          addItemStatus: AddItemStatus.error,
          errorMessage: data['message'] ?? tr('server_error'),
          statusCode: value.statusCode,
        ));
      }
    } catch (e) {
      logger.e('Error adding to cart: $e');
      emit(state.copyWith(
        addItemStatus: AddItemStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> updateCartItem(
      {required int itemId, required num quantity}) async {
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
        getCart(withoutReload: true);
        getCartCounts(withoutReload: true);
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(
          state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> deleteCartItem({required int itemId}) async {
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
        getCart(withoutReload: true);
        getCartCounts(withoutReload: true);
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(
          state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> deleteCart() async {
    final token = await UserModel.getToken;
    emit(CartState(status: CartStatus.loading, cartCounts: state.cartCounts));

    await _api.postData(
      body: {},
      ApiNames.deleteCart,
      token: token,
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(CartState(
            status: CartStatus.deleted,
            cartCounts: CartCountsModel(amount: 0, itemsCount: 0)));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(
          state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> updateDeliveryType(
      {required int deliveryType, int? carId, required int? cartId}) async {
    // emit(state.copyWith(
    //   status: CartStatus.loading,
    // ));
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.updateDeliveryType,
      body: {
        'cart_id': cartId,
        'delivery_type': deliveryType,
        'car_id': carId,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        var deliveryType = (data['cart']['delivery_type'] as num?)?.toInt();
        emit(state.copyWith(
            status: CartStatus.loaded,
            errorMessage: null,
            cart: state.cart?.copyWith(deliveryTypeId: deliveryType)));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(
          state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> applyCoupon({required CouponModel coupon}) async {
    emit(state.copyWith(
      status: CartStatus.loaded,
      couponStatus: CouponStatus.loading,
    ));
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.applyCoupon,
      body: {
        'coupon': coupon.code,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(state.copyWith(
            status: CartStatus.loaded,
            couponStatus: CouponStatus.loaded,
            appliedCoupon: coupon,
            cart: CartModel.fromJson(data['data'])));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            couponStatus: CouponStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            appliedCoupon: CouponModel(),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(state.copyWith(
          couponStatus: CouponStatus.error,
          errorMessage: e.toString(),
          appliedCoupon: CouponModel()));
    });
  }

  Future<void> deleteCoupon(int? couponId) async {
    emit(state.copyWith(
        status: CartStatus.loaded,
        deleteCouponStatus: DeleteCouponStatus.loading));
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.deleteCoupon,
      body: {'id': couponId},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(state.copyWith(
            status: CartStatus.loaded,
            deleteCouponStatus: DeleteCouponStatus.loaded,
            cart: CartModel.fromJson(data['data']),
            appliedCoupon: CouponModel()));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(state.copyWith(
            deleteCouponStatus: DeleteCouponStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
        getCart(withoutReload: true);
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(state.copyWith(
          deleteCouponStatus: DeleteCouponStatus.error,
          errorMessage: e.toString()));
    });
  }

  void clearCouponError() {
    emit(state.copyWith(couponStatus: CouponStatus.initial));
  }

  Future<void> checkCoupon({required String coupon}) async {
    emit(state.copyWith(
      status: CartStatus.loaded,
      couponStatus: CouponStatus.loading,
      couponValidation: null,
    ));
    final token = await UserModel.getToken;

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
        applyCoupon(coupon: CouponModel.fromJson(data['data']));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(state.copyWith(
            status: CartStatus.loaded,
            couponStatus: CouponStatus.error,
            // errorMessage: data['message'] ?? tr('server_error'),
            appliedCoupon: null,
            couponValidation: data['message'] ?? tr('wrong_code'),
            statusCode: value.statusCode));
        if (state.appliedCoupon?.id != null) {
          deleteCoupon(state.appliedCoupon?.id);
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');

      emit(state.copyWith(
        status: CartStatus.loaded,
        couponStatus: CouponStatus.error,
        errorMessage: e.toString(),
        appliedCoupon: null,
      ));
    });
  }

  Future<void> getCartCounts({bool withoutReload = false}) async {
    // if (!withoutReload) emit(GetCartCountsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.getCartCounts,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(state.copyWith(
            cartCounts: CartCountsModel.fromJson(data['data']),
            addItemStatus: AddItemStatus.initial,
            errorMessage: null));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(state.copyWith(
            errorMessage: data['message'] ?? tr('server_error'),
            addItemStatus: AddItemStatus.initial,
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');

      emit(state.copyWith(
          errorMessage: e.toString(), addItemStatus: AddItemStatus.initial));
    });
  }

  bool isLastMainMeal() {
    var items = state.cart?.details ?? [];

    int mainMealCount =
        items.where((item) => item.meal?.orderTogether == false).length;
    final hasOrderTogether =
        items.any((item) => item.meal?.orderTogether == true);

    return mainMealCount == 1 && hasOrderTogether;
  }

  Future<void> getCart({bool withoutReload = false}) async {
    if (!withoutReload) {
      emit(CartState(status: CartStatus.loading, cartCounts: state.cartCounts));
    }
    final token = await UserModel.getToken;
    // if (!withoutReload) cart = null;

    try {
      final value = await _api.getData(ApiNames.getCart, token: token);
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        final cart =
            data['data'] != null ? CartModel.fromJson(data['data']) : null;
        emit(state.copyWith(
          status: CartStatus.loaded,
          cart: cart,
          addItemStatus: AddItemStatus.initial,
          appliedCoupon: cart?.coupon ?? CouponModel(),
          errorMessage: null,
          couponValidation: null,
        ));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            addItemStatus: AddItemStatus.initial,
            statusCode: value.statusCode));
      }
    } catch (e) {
      logger.e('error:$e.t');
      emit(state.copyWith(
          status: CartStatus.error,
          errorMessage: e.toString(),
          addItemStatus: AddItemStatus.initial));
    }
  }
}
