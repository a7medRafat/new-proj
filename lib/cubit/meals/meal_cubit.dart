import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'meals_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class MealCubit extends Cubit<MealsStates> {
  MealCubit() : super(MealsInitState());

  final _api = DioHelper.instance;
  final logger = Logger();
  static MealCubit get(context) => BlocProvider.of(context);

  // MealModel meal;
  List<MealModel>? orderTogetherMeals;

  Future<void> getMealDetails({required int? mealId}) async {
    emit(GetMealDetailsLoadingState());

    try {
      final token = await UserModel.getToken;

      // Perform API call to get meal details
      final response = await _api.getData(
        '${ApiNames.getMeals}/$mealId',
        token: token,
      );

      final data = response.data;

      if (response.statusCode == 200 && data['status']) {
        final MealModel meal = MealModel.fromJson(data['data']);
        emit(GetMealDetailsSuccessState(
          message: data['message'] ?? "",
          meal: meal,
        ));
      } else {
        if (response.statusCode == 401) {
          await UserModel.removeUserData();
        }
        emit(GetMealDetailsErrorState(
          data['message'] ?? tr('server_error'),
          statusCode: response.statusCode,
        ));
      }
    } catch (e, s) {
      logger.e('Error fetching meal details: $e\nStacktrace: $s');
      emit(GetMealDetailsErrorState(
        e.toString(),
      ));
    }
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
        UserModel.removeUserData();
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
      logger.e('error:$e message :$s');
      emit(AddFavMealErrorState(e.toString()));
    });
  }

  Future<void> getOrderTogetherMeals({
    required int? branchId,
    required int? mealCategoryId,
  }) async {
    emit(GetMealsLoadingState());

    try {
      final token = await UserModel.getToken;

      // Fetch data
      final response = await _api.getData(
        ApiNames.getMeals,
        query: {
          'branch_id': branchId,
          'meal_category_id': mealCategoryId,
          'order_together': 1,
        },
        token: token,
      );

      final data = response.data;

      if (response.statusCode == 200 && data['status']) {
        // Map response data to models more efficiently using List.generate
        orderTogetherMeals = (data['data'] as List<dynamic>?)
            ?.map((json) => MealModel.fromJson(json))
            .toList();

        emit(GetMealsSuccessState(message: data['message'] ?? ""));
      } else {
        if (response.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(GetMealsErrorState(
          data['message'] ?? tr('server_error'),
          statusCode: response.statusCode,
        ));
      }
    } catch (e, s) {
      // Centralized error logging
      logger.e('Error: $e, Stacktrace: $s');
      emit(GetMealsErrorState(e.toString()));
    }
  }
}
