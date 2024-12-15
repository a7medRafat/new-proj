abstract class FavoriteLocationsStates {}

class favoriteLocationsInitState extends FavoriteLocationsStates {}

class AddFavLocationSuccessState extends FavoriteLocationsStates {
  AddFavLocationSuccessState({required this.message});
  String message;
}

class AddFavLocationErrorState extends FavoriteLocationsStates {
  AddFavLocationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddFavLocationLoadingState extends FavoriteLocationsStates {}

class GetFavLocationSuccessState extends FavoriteLocationsStates {
  GetFavLocationSuccessState({required this.message});
  String message;
}

class GetFavLocationErrorState extends FavoriteLocationsStates {
  GetFavLocationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetFavLocationLoadingState extends FavoriteLocationsStates {}
