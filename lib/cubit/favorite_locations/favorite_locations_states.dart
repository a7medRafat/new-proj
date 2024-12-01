abstract class favoriteLocationsStates {}

class favoriteLocationsInitState extends favoriteLocationsStates {}

class AddFavLocationSuccessState extends favoriteLocationsStates {
  AddFavLocationSuccessState({required this.message});
  String message;
}

class AddFavLocationErrorState extends favoriteLocationsStates {
  AddFavLocationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddFavLocationLoadingState extends favoriteLocationsStates {}

class GetFavLocationSuccessState extends favoriteLocationsStates {
  GetFavLocationSuccessState({required this.message});
  String message;
}

class GetFavLocationErrorState extends favoriteLocationsStates {
  GetFavLocationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetFavLocationLoadingState extends favoriteLocationsStates {}
