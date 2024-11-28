import 'package:jai/models/branch_model.dart';

abstract class BranchesStates {}

class BranchesInitState extends BranchesStates {}

class GetBranchesSuccessState extends BranchesStates {
  GetBranchesSuccessState({required this.message});
  String message;
}

class GetBranchesErrorState extends BranchesStates {
  GetBranchesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetBranchesLoadingState extends BranchesStates {}

class GetFilterBranchesSuccessState extends BranchesStates {
  GetFilterBranchesSuccessState({required this.message});
  String message;
}

class GetFilterBranchesErrorState extends BranchesStates {
  GetFilterBranchesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetFilterBranchesLoadingState extends BranchesStates {}

class SearchBranchesSuccessState extends BranchesStates {
  SearchBranchesSuccessState({required this.message});
  String message;
}

class SearchBranchesErrorState extends BranchesStates {
  SearchBranchesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class SearchBranchesLoadingState extends BranchesStates {}

class GetBranchDetailsSuccessState extends BranchesStates {
  GetBranchDetailsSuccessState({required this.message, required this.branch});
  String message;
  BranchModel branch;
}

class GetBranchDetailsErrorState extends BranchesStates {
  GetBranchDetailsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetBranchDetailsLoadingState extends BranchesStates {}

class GetSpecialOfferBranchesSuccessState extends BranchesStates {
  GetSpecialOfferBranchesSuccessState({this.message});
  String? message;
}

class GetSpecialOfferBranchesErrorState extends BranchesStates {
  GetSpecialOfferBranchesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetHomeBranchesDataLoadingState extends BranchesStates {}

class GetHomeBranchesDataSuccessState extends BranchesStates {
  GetHomeBranchesDataSuccessState(
      {required this.branches, required this.specialOffersBranches});
  List<BranchModel>? branches;
  List<BranchModel>? specialOffersBranches;
}

class GetHomeBranchesDataErrorState extends BranchesStates {
  GetHomeBranchesDataErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetSpecialOfferBranchesLoadingState extends BranchesStates {}

class AddFavBranchSuccessState extends BranchesStates {
  AddFavBranchSuccessState({required this.message, required this.isFav});
  String message;
  bool isFav;
}

class AddFavBranchErrorState extends BranchesStates {
  AddFavBranchErrorState(this.message, this.oldFav, {this.statusCode});
  String message;
  int? statusCode;
  bool oldFav;
}

class AddFavBranchLoadingState extends BranchesStates {}

class GetFavBranchesSuccessState extends BranchesStates {
  GetFavBranchesSuccessState({required this.message});
  String message;
}

class GetFavBranchesErrorState extends BranchesStates {
  GetFavBranchesErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetFavBranchesLoadingState extends BranchesStates {}

class RateBranchSuccessState extends BranchesStates {
  RateBranchSuccessState({required this.message});
  String message;
}

class RateBranchErrorState extends BranchesStates {
  RateBranchErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class RateBranchLoadingState extends BranchesStates {}
