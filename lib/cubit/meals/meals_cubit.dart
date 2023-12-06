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
  List<MealModel>? orderTogetherMeals;
  MealModel? meal;
  List<MealModel>? favMeals;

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

  Future<void> getMeals(int branchId, int categoryId, int orderTogether) async {
    emit(GetMealsLoadingState());
    final token = await UserModel.getToken;

    orderTogether == 0 ? meals = null : orderTogetherMeals = null;
    await _api
        .getData(
      ApiNames.getMeals,
      query: {
        'branch_id': branchId,
        'meal_category_id': categoryId,
        'order_together': orderTogether,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (orderTogether == 1) {
          orderTogetherMeals = [];

          for (final faq in data['data']) {
            orderTogetherMeals?.add(MealModel.fromJson(faq));
          }
        } else {
          meals = [];

          for (final faq in data['data']) {
            meals?.add(MealModel.fromJson(faq));
          }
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

  Future<void> getMealDetails(int id) async {
    emit(GetMealDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getMeals}/$id',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        meal = MealModel.fromJson(data['data']);

        emit(GetMealDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(GetMealDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetMealDetailsErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(GetMealDetailsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetMealDetailsErrorState('${data['message']}'));
        } else {
          emit(GetMealDetailsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetMealDetailsErrorState(e.toString()));
    });
  }

  Future<void> addFavMeal(int? mealId) async {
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
        emit(AddFavMealErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddFavMealErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(AddFavMealErrorState(e.toString()));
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
        emit(GetFavMealsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetFavMealsErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(GetFavMealsErrorState(e.toString()));
    });
  }
}
