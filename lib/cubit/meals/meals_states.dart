import 'package:jai/models/branch_meal_category_model.dart';

abstract class MealsStates {}

class MealsInitState extends MealsStates {}

class GetBranchMealCategoriesSuccessState extends MealsStates {
  GetBranchMealCategoriesSuccessState(
      {required this.message, required this.mealCategories});
  String message;
  List<BranchMealCategoryModel> mealCategories;
}

class GetBranchMealCategoriesErrorState extends MealsStates {
  GetBranchMealCategoriesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetBranchMealCategoriesLoadingState extends MealsStates {}

class GetMealsSuccessState extends MealsStates {
  GetMealsSuccessState({required this.message});
  String message;
}

class GetMealsErrorState extends MealsStates {
  GetMealsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetMealsLoadingState extends MealsStates {}

class GetMealDetailsSuccessState extends MealsStates {
  GetMealDetailsSuccessState({required this.message});
  String message;
}

class GetMealDetailsErrorState extends MealsStates {
  GetMealDetailsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetMealDetailsLoadingState extends MealsStates {}

class AddFavMealSuccessState extends MealsStates {
  AddFavMealSuccessState({required this.message});
  String message;
}

class AddFavMealErrorState extends MealsStates {
  AddFavMealErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class AddFavMealLoadingState extends MealsStates {}

class GetFavMealsSuccessState extends MealsStates {
  GetFavMealsSuccessState({required this.message});
  String message;
}

class GetFavMealsErrorState extends MealsStates {
  GetFavMealsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetFavMealsLoadingState extends MealsStates {}
