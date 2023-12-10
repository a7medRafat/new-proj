import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// import '../../res/res_api_names.dart';
import 'location_states.dart';

class LocationCubit extends Cubit<LocationStates> {
  LocationCubit() : super(LocationInitState());

  static LocationCubit get(context) => BlocProvider.of(context);

  String? subLocality;
  String? location;
  LatLng? selectedLocation;
  LatLng? startLocation;
  LatLng? endLocation;

  updateLocation(LatLng newLocation) {
    selectedLocation = newLocation;
    emit(state);
  }
}
