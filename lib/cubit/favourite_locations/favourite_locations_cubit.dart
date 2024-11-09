import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/favourite_location_model.dart';
import 'package:jai/models/user_model.dart';

import 'favourite_locations_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class FavouriteLocationsCubit extends Cubit<FavouriteLocationsStates> {
  FavouriteLocationsCubit() : super(FavouriteLocationsInitState());

  final _api = DioHelper.instance;

  static FavouriteLocationsCubit get(context) => BlocProvider.of(context);

  List<FavouriteLocationModel>? favouriteLocations;

  Future<void> addFavLocation(String name, String lat, String long) async {
    emit(AddFavLocationLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addFavLocations,
      body: {
        'name': name,
        'address_lat': lat,
        'address_long': long,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (data['data'] == 1) {
          getFavLocations();
          emit(AddFavLocationErrorState(data['message'],
              statusCode: value.statusCode));
        } else {
          favouriteLocations ??= [];

          favouriteLocations
              ?.add(FavouriteLocationModel.fromJson(data['data']));
          emit(AddFavLocationSuccessState(message: data['message']));
        }
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(AddFavLocationErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddFavLocationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(AddFavLocationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddFavLocationErrorState('${data['message']}'));
        } else {
          emit(AddFavLocationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddFavLocationErrorState(e.toString()));
    });
  }

  Future<void> deleteFavLocation(int id) async {
    emit(AddFavLocationLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addFavLocations,
      body: {'id': id},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        favouriteLocations?.removeWhere((location) => location.id == id);

        emit(AddFavLocationSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(AddFavLocationErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddFavLocationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(AddFavLocationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddFavLocationErrorState('${data['message']}'));
        } else {
          emit(AddFavLocationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddFavLocationErrorState(e.toString()));
    });
  }

  Future<void> getFavLocations() async {
    emit(GetFavLocationLoadingState());
    final token = await UserModel.getToken;

    favouriteLocations = null;
    await _api
        .getData(
      ApiNames.getFavLocations,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        favouriteLocations = data['data']
            .map<FavouriteLocationModel>(
                (location) => FavouriteLocationModel.fromJson(location))
            .toList();

        emit(GetFavLocationSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetFavLocationErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetFavLocationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetFavLocationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetFavLocationErrorState('${data['message']}'));
        } else {
          emit(GetFavLocationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetFavLocationErrorState(e.toString()));
    });
  }
}
