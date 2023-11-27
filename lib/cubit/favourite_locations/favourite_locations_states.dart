abstract class FavouriteLocationsStates {}

class FavouriteLocationsInitState extends FavouriteLocationsStates {}

class AddFavLocationSuccessState extends FavouriteLocationsStates {
  AddFavLocationSuccessState({required this.message});
  String message;
}

class AddFavLocationErrorState extends FavouriteLocationsStates {
  AddFavLocationErrorState(this.error);
  String error;
}

class AddFavLocationLoadingState extends FavouriteLocationsStates {}

class GetFavLocationSuccessState extends FavouriteLocationsStates {
  GetFavLocationSuccessState({required this.message});
  String message;
}

class GetFavLocationErrorState extends FavouriteLocationsStates {
  GetFavLocationErrorState(this.error);
  String error;
}

class GetFavLocationLoadingState extends FavouriteLocationsStates {}
