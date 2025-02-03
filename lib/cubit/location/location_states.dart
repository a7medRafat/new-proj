import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class LocationStates {}

class LocationInitState extends LocationStates {}

class GetLocationLoadingState extends LocationStates {}

class GetLocationSuccessState extends LocationStates {}

class GetLocationErrorState extends LocationStates {}

class GetShortLinkLoadingState extends LocationStates {}

class GetShortLinkSuccessState extends LocationStates {}

class GetShortLinkErrorState extends LocationStates {}


//edit location states

class EditLocationLoadingState extends LocationStates {}

class EditLocationSuccessdState extends LocationStates {
  final LatLng newLocation;
  EditLocationSuccessdState(this.newLocation);
}

class EditLocationErrorState extends LocationStates {
  EditLocationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}