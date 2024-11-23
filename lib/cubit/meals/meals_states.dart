import 'package:jai/models/branch_meal_category_model.dart';
import 'package:jai/models/meal_model.dart';

abstract class MealsStates {}

class MealsInitState extends MealsStates {}

class GetBranchMealCategoriesSuccessState extends MealsStates {
  GetBranchMealCategoriesSuccessState(
      {required this.message, required this.mealCategories});
  String message;
  List<BranchMealCategoryModel> mealCategories;
}

class GetBranchMealCategoriesErrorState extends MealsStates {
  GetBranchMealCategoriesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetBranchMealCategoriesLoadingState extends MealsStates {}

class GetMealsSuccessState extends MealsStates {
  GetMealsSuccessState({required this.message});
  String message;
}

class GetMealsErrorState extends MealsStates {
  GetMealsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetMealsLoadingState extends MealsStates {}

class GetMealDetailsSuccessState extends MealsStates {
  GetMealDetailsSuccessState({required this.message, required this.meal});
  String message;
  MealModel meal;
}

class GetMealDetailsErrorState extends MealsStates {
  GetMealDetailsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetMealDetailsLoadingState extends MealsStates {}

class AddFavMealSuccessState extends MealsStates {
  AddFavMealSuccessState({required this.message});
  String message;
}

class AddFavMealErrorState extends MealsStates {
  AddFavMealErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddFavMealLoadingState extends MealsStates {}

class GetFavMealsSuccessState extends MealsStates {
  GetFavMealsSuccessState({required this.message});
  String message;
}

class GetFavMealsErrorState extends MealsStates {
  GetFavMealsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetFavMealsLoadingState extends MealsStates {}
