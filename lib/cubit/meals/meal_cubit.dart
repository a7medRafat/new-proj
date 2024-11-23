import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/user_model.dart';

import 'meals_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class MealCubit extends Cubit<MealsStates> {
  MealCubit() : super(MealsInitState());

  final _api = DioHelper.instance;

  static MealCubit get(context) => BlocProvider.of(context);

  // MealModel meal;
  List<MealModel>? orderTogetherMeals;

  Future<void> getMealDetails({required int? mealId}) async {
    emit(GetMealDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getMeals}/$mealId',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        MealModel meal = MealModel.fromJson(data['data']);

        emit(GetMealDetailsSuccessState(
            message: data['message'] ?? "", meal: meal));
      } else {
        if (value.statusCode == 401) {
          UserModel.deleteToken();
        }
        emit(GetMealDetailsErrorState(data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetMealDetailsErrorState(e.toString()));
    });
  }

  Future<void> addFavMeal({required int? mealId}) async {
    emit(AddFavMealLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addFavMeal,
      body: {
        'meal_id': mealId,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(AddFavMealSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(AddFavMealErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddFavMealErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(AddFavMealErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddFavMealErrorState('${data['message']}'));
        } else {
          emit(AddFavMealErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddFavMealErrorState(e.toString()));
    });
  }

  Future<void> getOrderTogetherMeals(
      {required int? branchId, required int? mealCategoryId}) async {
    emit(GetMealsLoadingState());
    final token = await UserModel.getToken;

    orderTogetherMeals = null;
    await _api
        .getData(
      ApiNames.getMeals,
      query: {
        'branch_id': branchId,
        'meal_category_id': mealCategoryId,
        'order_together': 1,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        orderTogetherMeals = [];

        for (final faq in data['data']) {
          orderTogetherMeals?.add(MealModel.fromJson(faq));
        }

        emit(GetMealsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetMealsErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetMealsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetMealsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetMealsErrorState('${data['message']}'));
        } else {
          emit(GetMealsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetMealsErrorState(e.toString()));
    });
  }
}
