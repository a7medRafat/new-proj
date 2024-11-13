// import 'package:dio/dio.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:jai/core/service/dio_helper.dart';
// import 'package:jai/core/utils/app_constants.dart';
// import 'package:jai/models/car_model.dart';
// import 'package:jai/models/user_model.dart';

// import 'cars_states.dart';

// export 'package:flutter_bloc/flutter_bloc.dart';

// class CarCubit extends Cubit<CarsStates> {
//   CarCubit(this.car) : super(CarsInitState());

//   final _api = DioHelper.instance;

//   static CarCubit get(context) => BlocProvider.of(context);

//   CarModel car;

//   Future<void> deleteCarImage(int imageId) async {
//     emit(DeleteCarImageLoadingState());
//     final token = await UserModel.getToken;

//     await _api
//         .getData(
//       '${ApiNames.deleteCarImage}/$imageId',
//       token: token,
//     )
//         .then((value) async {
//       final data = value.data;

//       if (value.statusCode == 200 && data['status']) {
//         car.images?.removeWhere((image) => image.id == imageId);
//         emit(DeleteCarImageSuccessState(message: data['message']));
//       } else if (value.statusCode == 401) {
//         UserModel.deleteToken();
//         emit(DeleteCarImageErrorState(data['message'],
//             statusCode: value.statusCode));
//       } else if (value.statusCode == 404) {
//         emit(DeleteCarImageErrorState(data['message']));
//       } else if (value.statusCode == 442) {
//         emit(DeleteCarImageErrorState(data['message']));
//       } else {
//         if (data['message'] != null) {
//           emit(DeleteCarImageErrorState('${data['message']}'));
//         } else {
//           emit(DeleteCarImageErrorState(tr('server_error')));
//         }
//       }
//     }).catchError((e, s) {
//       debugPrint(e.toString());
//       debugPrint(s.toString());
//       emit(DeleteCarImageErrorState(e.toString()));
//     });
//   }
// }
