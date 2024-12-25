import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/favorite_location_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'favorite_locations_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class favoriteLocationsCubit extends Cubit<FavoriteLocationsStates> {
  favoriteLocationsCubit() : super(favoriteLocationsInitState());

  final _api = DioHelper.instance;
  final logger = Logger();
  static favoriteLocationsCubit get(context) => BlocProvider.of(context);

  List<FavoriteLocationModel>? favoriteLocations;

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
          favoriteLocations ??= [];

          favoriteLocations?.add(FavoriteLocationModel.fromJson(data['data']));
          emit(AddFavLocationSuccessState(message: data['message']));
        }
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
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
      logger.e('error:$e message :$s');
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
        favoriteLocations?.removeWhere((location) => location.id == id);

        emit(AddFavLocationSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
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
      logger.e('error:$e message :$s');
      emit(AddFavLocationErrorState(e.toString()));
    });
  }

  Future<void> getFavLocations() async {
    emit(GetFavLocationLoadingState());
    final token = await UserModel.getToken;

    favoriteLocations = null;
    await _api
        .getData(
      ApiNames.getFavLocations,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        favoriteLocations = data['data']
            .map<FavoriteLocationModel>(
                (location) => FavoriteLocationModel.fromJson(location))
            .toList();

        emit(GetFavLocationSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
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
      logger.e('error:$e message :$s');
      emit(GetFavLocationErrorState(e.toString()));
    });
  }
}
