import 'package:easy_localization/easy_localization.dart';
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
        emit(
            AddToCartErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddToCartErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(AddToCartErrorState(e.toString()));
    });
  }

  Future<void> applyCoupon({required String coupon}) async {
    emit(ApplyCouponLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.applyCoupon,
      query: {
        'code': coupon,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        appliedCoupon = CouponModel.fromJson(data['data']);
        emit(ApplyCouponSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        appliedCoupon = null;
        emit(ApplyCouponErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        appliedCoupon = null;
        emit(ApplyCouponErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        appliedCoupon = null;
        emit(ApplyCouponErrorState(data['message']));
      } else {
        appliedCoupon = null;
        if (data['message'] != null) {
          emit(ApplyCouponErrorState('${data['message']}'));
        } else {
          emit(ApplyCouponErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      appliedCoupon = null;
      print(e);
      print(s);
      emit(ApplyCouponErrorState(e.toString()));
    });
  }

  Future<void> getCartCounts() async {
    emit(GetCartCountsLoadingState());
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
      print(e);
      print(s);
      emit(GetCartCountsErrorState(e.toString()));
    });
  }

  Future<void> getCart() async {
    emit(GetCartLoadingState());
    final token = await UserModel.getToken;

    cart = null;
    await _api
        .getData(
      ApiNames.getCart,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (data['cart'] != null) {
        } else {
          cart = CartModel.fromJson(data['data']);
        }
        emit(GetCartSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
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
      print(e);
      print(s);
      emit(GetCartErrorState(e.toString()));
    });
  }
}
