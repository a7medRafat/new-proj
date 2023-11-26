abstract class MealsStates {}

class MealsInitState extends MealsStates {}

class GetBranchMealCategoriesSuccessState extends MealsStates {
  GetBranchMealCategoriesSuccessState({required this.message});
  String message;
}

class GetBranchMealCategoriesErrorState extends MealsStates {
  GetBranchMealCategoriesErrorState(this.error);
  String error;
}

class GetBranchMealCategoriesLoadingState extends MealsStates {}

class GetMealsSuccessState extends MealsStates {
  GetMealsSuccessState({required this.message});
  String message;
}

class GetMealsErrorState extends MealsStates {
  GetMealsErrorState(this.error);
  String error;
}

class GetMealsLoadingState extends MealsStates {}
