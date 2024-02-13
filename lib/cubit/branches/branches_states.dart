abstract class BranchesStates {}

class BranchesInitState extends BranchesStates {}

class GetBranchesSuccessState extends BranchesStates {
  GetBranchesSuccessState({required this.message});
  String message;
}

class GetBranchesErrorState extends BranchesStates {
  GetBranchesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetBranchesLoadingState extends BranchesStates {}

class GetFilterBranchesSuccessState extends BranchesStates {
  GetFilterBranchesSuccessState({required this.message});
  String message;
}

class GetFilterBranchesErrorState extends BranchesStates {
  GetFilterBranchesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetFilterBranchesLoadingState extends BranchesStates {}

class SearchBranchesSuccessState extends BranchesStates {
  SearchBranchesSuccessState({required this.message});
  String message;
}

class SearchBranchesErrorState extends BranchesStates {
  SearchBranchesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class SearchBranchesLoadingState extends BranchesStates {}

class GetBranchDetailsSuccessState extends BranchesStates {
  GetBranchDetailsSuccessState({required this.message});
  String message;
}

class GetBranchDetailsErrorState extends BranchesStates {
  GetBranchDetailsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetBranchDetailsLoadingState extends BranchesStates {}

class GetSpecialOfferBranchesSuccessState extends BranchesStates {
  GetSpecialOfferBranchesSuccessState({this.message});
  String? message;
}

class GetSpecialOfferBranchesErrorState extends BranchesStates {
  GetSpecialOfferBranchesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetSpecialOfferBranchesLoadingState extends BranchesStates {}

class AddFavBranchSuccessState extends BranchesStates {
  AddFavBranchSuccessState({required this.message});
  String message;
}

class AddFavBranchErrorState extends BranchesStates {
  AddFavBranchErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class AddFavBranchLoadingState extends BranchesStates {}

class GetFavBranchesSuccessState extends BranchesStates {
  GetFavBranchesSuccessState({required this.message});
  String message;
}

class GetFavBranchesErrorState extends BranchesStates {
  GetFavBranchesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetFavBranchesLoadingState extends BranchesStates {}

class RateBranchSuccessState extends BranchesStates {
  RateBranchSuccessState({required this.message});
  String message;
}

class RateBranchErrorState extends BranchesStates {
  RateBranchErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class RateBranchLoadingState extends BranchesStates {}
