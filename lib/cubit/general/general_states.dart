abstract class GeneralStates {}

class GeneralInitState extends GeneralStates {}

class GetDataSuccessState extends GeneralStates {
  GetDataSuccessState({required this.message});
  String message;
}

class GetDataErrorState extends GeneralStates {
  GetDataErrorState(this.error);
  String error;
}

class GetDataLoadingState extends GeneralStates {}
