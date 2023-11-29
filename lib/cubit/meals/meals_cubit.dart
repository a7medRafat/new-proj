import 'package:easy_localization/easy_localization.dart';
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

  List<BranchMealCategoryModel>? mealCategories;
  List<MealModel>? meals;

  Future<void> getBranchMealCategories(int branchId) async {
    emit(GetBranchMealCategoriesLoadingState());
    final token = await UserModel.getToken;

    mealCategories = null;
    await _api
        .getData(
      ApiNames.getBranchMealCategories,
      query: {'branch_id': branchId},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        mealCategories = [];

        for (final faq in data['data']) {
          mealCategories?.add(BranchMealCategoryModel.fromJson(faq));
        }

        emit(GetBranchMealCategoriesSuccessState(
            message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(GetBranchMealCategoriesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchMealCategoriesErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(GetBranchMealCategoriesErrorState(e.toString()));
    });
  }

  Future<void> getMeals(int branchId, int categoryId) async {
    emit(GetMealsLoadingState());
    final token = await UserModel.getToken;

    meals = null;
    await _api
        .getData(
      ApiNames.geMeals,
      query: {
        'branch_id': branchId,
        'meal_category_id': categoryId,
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
        emit(GetMealsErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetMealsErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(GetMealsErrorState(e.toString()));
    });
  }
}
