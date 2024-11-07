import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_meal_category_model.dart';
import 'package:jai/models/meal_model.dart';
import 'package:jai/models/user_model.dart';

import 'meals_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class MealsCubit extends Cubit<MealsStates> {
  MealsCubit() : super(MealsInitState());

  final _api = DioHelper.instance;

  static MealsCubit get(context) => BlocProvider.of(context);

  // List<BranchMealCategoryModel>? mealCategories;
  List<MealModel>? meals;
  List<MealModel>? favMeals;

  Future<void> getBranchMealCategories(int branchId) async {
    emit(GetBranchMealCategoriesLoadingState());
    final token = await UserModel.getToken;

    List<BranchMealCategoryModel>? mealCategories = [];
    await _api
        .getData(
      ApiNames.getBranchMealCategories,
      query: {'branch_id': branchId},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        mealCategories = data['data']
            .map<BranchMealCategoryModel>((notification) =>
                BranchMealCategoryModel.fromJson(notification))
            .toList();

        emit(GetBranchMealCategoriesSuccessState(
            mealCategories: mealCategories ?? [],
            message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetBranchMealCategoriesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchMealCategoriesErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetBranchMealCategoriesErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetBranchMealCategoriesErrorState('${data['message']}'));
        } else {
          emit(GetBranchMealCategoriesErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetBranchMealCategoriesErrorState(e.toString()));
    });
  }

  Future<void> getMeals(int branchId, int categoryId) async {
    emit(GetMealsLoadingState());
    final token = await UserModel.getToken;

    meals = null;
    await _api
        .getData(
      ApiNames.getMeals,
      query: {
        'branch_id': branchId,
        'meal_category_id': categoryId,
        'order_together': 0,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        meals = [];

        for (final faq in data['data']) {
          meals?.add(MealModel.fromJson(faq));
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

  Future<void> getFavMeals() async {
    emit(GetFavMealsLoadingState());
    final token = await UserModel.getToken;

    favMeals = null;
    await _api
        .getData(
      ApiNames.getFavMeals,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        favMeals = [];

        for (final branch in data['data']) {
          favMeals?.add(MealModel.fromJson(branch));
        }

        emit(GetFavMealsSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetFavMealsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetFavMealsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetFavMealsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetFavMealsErrorState('${data['message']}'));
        } else {
          emit(GetFavMealsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetFavMealsErrorState(e.toString()));
    });
  }
}
