abstract class BranchesStates {}

class BranchesInitState extends BranchesStates {}

class GetBranchesSuccessState extends BranchesStates {
  GetBranchesSuccessState({required this.message});
  String message;
}

class GetBranchesErrorState extends BranchesStates {
  GetBranchesErrorState(this.error);
  String error;
}

class GetBranchesLoadingState extends BranchesStates {}

class AddFavBranchSuccessState extends BranchesStates {
  AddFavBranchSuccessState({required this.message});
  String message;
}

class AddFavBranchErrorState extends BranchesStates {
  AddFavBranchErrorState(this.error);
  String error;
}

class AddFavBranchLoadingState extends BranchesStates {}

class GetFavBranchesSuccessState extends BranchesStates {
  GetFavBranchesSuccessState({required this.message});
  String message;
}

class GetFavBranchesErrorState extends BranchesStates {
  GetFavBranchesErrorState(this.error);
  String error;
}

class GetFavBranchesLoadingState extends BranchesStates {}
