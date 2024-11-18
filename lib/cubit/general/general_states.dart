import 'package:jai/models/settings_model.dart';
import 'package:jai/models/slider_model.dart';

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

class GetFaqSuccessState extends GeneralStates {
  GetFaqSuccessState({required this.message});
  String message;
}

class GetFaqErrorState extends GeneralStates {
  GetFaqErrorState(this.error);
  String error;
}

class GetFaqLoadingState extends GeneralStates {}

class GetSettingsSuccessState extends GeneralStates {
  GetSettingsSuccessState({required this.message, required this.settings});
  String message;
  SettingsModel? settings;
}

class GetSettingsErrorState extends GeneralStates {
  GetSettingsErrorState(this.error);
  String error;
}

class GetSettingsLoadingState extends GeneralStates {}

class GetSlidersSuccessState extends GeneralStates {
  GetSlidersSuccessState(
      {required this.message,
      required this.sliders,
      required this.sliderCount});
  List<SliderModel> sliders;
  int sliderCount;
  String message;
}

class GetSlidersErrorState extends GeneralStates {
  GetSlidersErrorState(this.error);
  String error;
}

class GetSlidersLoadingState extends GeneralStates {}

class GetCancelReasonsSuccessState extends GeneralStates {
  GetCancelReasonsSuccessState({required this.message});
  String message;
}

class GetCancelReasonsErrorState extends GeneralStates {
  GetCancelReasonsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetCancelReasonsLoadingState extends GeneralStates {}

class GetCategoriesSuccessState extends GeneralStates {
  GetCategoriesSuccessState({required this.message});
  String message;
}

class GetCategoriesErrorState extends GeneralStates {
  GetCategoriesErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetCategoriesLoadingState extends GeneralStates {}
