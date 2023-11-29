import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/user_model.dart';

import 'cars_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class CarsCubit extends Cubit<CarsStates> {
  CarsCubit() : super(CarsInitState());

  final _api = DioHelper.instance;

  static CarsCubit get(context) => BlocProvider.of(context);

  List<CarModel>? cars;

  Future<void> addCar({
    required String type,
    required String color,
    required String plate,
    required List<XFile> images,
  }) async {
    emit(AddCarLoadingState());
    final token = await UserModel.getToken;

    final tmpImages = [];
    for (final image in images) {
      tmpImages.add(await MultipartFile.fromFile(image.path));
    }

    final data = FormData.fromMap({
      'type': type,
      'color': color,
      'plate': plate,
      'images': tmpImages,
    }, ListFormat.multiCompatible);

    await _api
        .postData(
      ApiNames.addCar,
      multiPartBody: data,
      body: {},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cars ??= [];
        cars?.add(CarModel.fromJson(data['data']));

        emit(AddCarSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        emit(AddCarErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddCarErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(AddCarErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddCarErrorState('${data['message']}'));
        } else {
          emit(AddCarErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(AddCarErrorState(e.toString()));
    });
  }

  Future<void> getCars() async {
    emit(GetCarsLoadingState());
    final token = await UserModel.getToken;

    cars = null;

    await _api
        .getData(
      ApiNames.getCars,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cars = [];

        for (final car in data['data']) {
          cars?.add(CarModel.fromJson(car));
        }

        emit(GetCarsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(GetCarsErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetCarsErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(GetCarsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetCarsErrorState('${data['message']}'));
        } else {
          emit(GetCarsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetCarsErrorState(e.toString()));
    });
  }

  Future<void> editCar({
    required int carId,
    required String type,
    required String color,
    required String plate,
    required List<XFile> images,
  }) async {
    emit(EditCarLoadingState());
    final token = await UserModel.getToken;

    final tmpImages = [];
    for (final image in images) {
      tmpImages.add(await MultipartFile.fromFile(image.path));
    }

    final data = FormData.fromMap({
      'type': type,
      'color': color,
      'plate': plate,
      'images': tmpImages,
    }, ListFormat.multiCompatible);

    await _api
        .postData(
      '${ApiNames.editCar}/$carId',
      multiPartBody: data,
      body: {},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cars?.removeWhere((car) => car.id == carId);
        cars?.add(CarModel.fromJson(data['data']));

        emit(EditCarSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        emit(EditCarErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(EditCarErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(EditCarErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(EditCarErrorState('${data['message']}'));
        } else {
          emit(EditCarErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(EditCarErrorState(e.toString()));
    });
  }

  Future<void> deleteCarImage(int carId, int imageId) async {
    emit(DeleteCarImageLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.deleteCarImage}/$imageId',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cars
            ?.firstWhere((car) => car.id == carId)
            .images
            ?.removeWhere((image) => image.id == imageId);
        emit(DeleteCarImageSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        emit(DeleteCarImageErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteCarImageErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(DeleteCarImageErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteCarImageErrorState('${data['message']}'));
        } else {
          emit(DeleteCarImageErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(DeleteCarImageErrorState(e.toString()));
    });
  }

  Future<void> deleteCar(int carId) async {
    emit(DeleteCarLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.deleteCar}/$carId',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cars?.removeWhere((image) => image.id == carId);
        emit(DeleteCarSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        emit(
            DeleteCarErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteCarErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(DeleteCarErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteCarErrorState('${data['message']}'));
        } else {
          emit(DeleteCarErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(DeleteCarErrorState(e.toString()));
    });
  }
}
