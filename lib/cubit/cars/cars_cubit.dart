import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/car_color_model.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'cars_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class CarsCubit extends Cubit<CarsStates> {
  CarsCubit() : super(CarsInitState());

  final _api = DioHelper.instance;
  var logger = Logger();
  static CarsCubit get(context) => BlocProvider.of(context);

  List<CarModel>? cars;
  List<CarColorModel>? colorList = [];

  Future<void> addCar({
    required String type,
    required int color,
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
        UserModel.deleteToken();
        emit(AddCarErrorState(data['message'], statusCode: value.statusCode));
      } else {
        emit(AddCarErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(AddCarErrorState(e.toString()));
    });
  }

  Future<void> editCar(
      {required String type,
      required int color,
      required String plate,
      required List<XFile> images,
      required List<int> removedImages,
      required int? carId}) async {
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
      if (removedImages.isNotEmpty) 'removed_images': removedImages
    }, ListFormat.multiCompatible);

    await _api
        .postData(
      '${ApiNames.editCar}/${carId}',
      multiPartBody: data,
      body: {},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        // car = CarModel.fromJson(data['data']);

        var index = cars?.indexWhere((car) => car.id == carId);
        if (index != null) {
          cars?[index] = CarModel.fromJson(data['data']);
        }

        emit(EditCarSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(EditCarErrorState(data['message'], statusCode: value.statusCode));
      } else {
        emit(EditCarErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(EditCarErrorState(e.toString()));
    });
  }

  Future<void> getCarColors() async {
    emit(GetColorsLoadingState());
    final token = await UserModel.getToken;
    List<CarColorModel>? colors;

    try {
      final value = await _api.getData(ApiNames.getCarColor, token: token);
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        // final tmpMap = data['data'].entries.map((entry) {
        //   num id = num.parse(entry.key);
        //   String data = entry.value;
        //   return {'id': id, 'data': data};
        // });

        colors = data['data']
            .map<CarColorModel>((color) => CarColorModel.fromJson(color))
            .toList();

        colorList = colors;
        emit(GetColorsSuccessState(
          colors: colors ?? [],
        ));
      } else if (value.statusCode == 401) {
        await UserModel.deleteToken();
        emit(GetColorsErrorState(data['message'], statusCode: 401));
      } else {
        emit(GetColorsErrorState(
          data['message'] ?? tr('server_error'),
          statusCode: value.statusCode,
        ));
      }
    } catch (e, s) {
      logger.e('error:$e message :$s');
      emit(GetColorsErrorState(e.toString()));
    }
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
        cars = data['data']
            .map<CarModel>((car) => CarModel.fromJson(car))
            .toList();

        emit(GetCarsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetCarsErrorState(data['message'], statusCode: value.statusCode));
      } else {
        emit(GetCarsErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetCarsErrorState(e.toString()));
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
        UserModel.deleteToken();
        emit(
            DeleteCarErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteCarErrorState(data['message']));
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
      logger.e('error:$e message :$s');
      emit(DeleteCarErrorState(e.toString()));
    });
  }
}
