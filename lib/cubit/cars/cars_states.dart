import 'package:jai/models/car_color_model.dart';

abstract class CarsStates {}

class CarsInitState extends CarsStates {}

class GetCarsSuccessState extends CarsStates {
  GetCarsSuccessState({required this.message});
  String message;
}

class GetCarsErrorState extends CarsStates {
  GetCarsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetCarsLoadingState extends CarsStates {}

class GetColorsSuccessState extends CarsStates {
  GetColorsSuccessState({required this.colors});
  List<CarColorModel> colors;
}

class GetColorsErrorState extends CarsStates {
  GetColorsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetColorsLoadingState extends CarsStates {}

class AddCarSuccessState extends CarsStates {
  AddCarSuccessState({required this.message});
  String message;
}

class AddCarErrorState extends CarsStates {
  AddCarErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class AddCarLoadingState extends CarsStates {}

class EditCarSuccessState extends CarsStates {
  EditCarSuccessState({required this.message});
  String message;
}

class EditCarErrorState extends CarsStates {
  EditCarErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class EditCarLoadingState extends CarsStates {}

class DeleteCarImageSuccessState extends CarsStates {
  DeleteCarImageSuccessState({required this.message});
  String message;
}

class DeleteCarImageErrorState extends CarsStates {
  DeleteCarImageErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteCarImageLoadingState extends CarsStates {}

class DeleteCarSuccessState extends CarsStates {
  DeleteCarSuccessState({required this.message});
  String message;
}

class DeleteCarErrorState extends CarsStates {
  DeleteCarErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteCarLoadingState extends CarsStates {}
