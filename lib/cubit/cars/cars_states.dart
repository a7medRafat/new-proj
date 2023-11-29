abstract class CarsStates {}

class CarsInitState extends CarsStates {}

class GetCarsSuccessState extends CarsStates {
  GetCarsSuccessState({required this.message});
  String message;
}

class GetCarsErrorState extends CarsStates {
  GetCarsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetCarsLoadingState extends CarsStates {}

class AddCarSuccessState extends CarsStates {
  AddCarSuccessState({required this.message});
  String message;
}

class AddCarErrorState extends CarsStates {
  AddCarErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class AddCarLoadingState extends CarsStates {}

class EditCarSuccessState extends CarsStates {
  EditCarSuccessState({required this.message});
  String message;
}

class EditCarErrorState extends CarsStates {
  EditCarErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class EditCarLoadingState extends CarsStates {}

class DeleteCarImageSuccessState extends CarsStates {
  DeleteCarImageSuccessState({required this.message});
  String message;
}

class DeleteCarImageErrorState extends CarsStates {
  DeleteCarImageErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class DeleteCarImageLoadingState extends CarsStates {}

class DeleteCarSuccessState extends CarsStates {
  DeleteCarSuccessState({required this.message});
  String message;
}

class DeleteCarErrorState extends CarsStates {
  DeleteCarErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class DeleteCarLoadingState extends CarsStates {}
