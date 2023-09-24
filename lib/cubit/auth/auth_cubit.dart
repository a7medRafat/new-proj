import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:home_kitchen/core/const.dart';

import '../../core/service/dio_helper.dart';
// import '../../res/res_api_names.dart';
import 'auth_states.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitState());

  final _api = DioHelper.instance;

  static AuthCubit get(context) => BlocProvider.of(context);

  // Future<void> login({
  //   required String email,
  //   required String password,
  // }) async {
  //   emit(LoginLoadingState());
  //   _api.postData(
  //     ApiNames.login,
  //     body: {'email': email, 'password': password},
  //   ).then((value) async {
  //     final data = value.data;
  //
  //     if (value.statusCode == 200) {
  //       token = data['data']['token'];
  //       emit(LoginSuccessState(
  //         message: data['message'],
  //         token: data['data']['token'],
  //       ));
  //     } else if (value.statusCode == 404) {
  //       emit(LoginErrorState(data['message']['errors'][0]));
  //     } else if (value.statusCode == 442) {
  //       emit(LoginErrorState(data['data']['message']));
  //     } else {
  //       emit(LoginErrorState('Server Error'));
  //     }
  //   }).catchError((e) {
  //     emit(LoginErrorState(e.toString()));
  //   });
  // }
  //
  // Future<void> signUp({
  //   required String fname,
  //   required String lname,
  //   required String email,
  //   required String pass,
  //   required String passRe,
  // }) async {
  //   emit(SignUpLoadingState());
  //   _api.postData(
  //     ApiNames.register,
  //     body: {
  //       'fname': fname,
  //       'lname': lname,
  //       'email': email,
  //       'password': pass,
  //       'password_confirmation': passRe,
  //     },
  //   ).then((value) async {
  //     final data = value.data;
  //
  //     if (value.statusCode == 200) {
  //       emit(SignUpSuccessState(data['message']));
  //     } else if (value.statusCode == 404) {
  //       emit(SignUpErrorState(data['data'][0]));
  //     } else if (value.statusCode == 442) {
  //       emit(SignUpErrorState(data['data']['message']));
  //     } else {
  //       emit(SignUpErrorState('Server Error'));
  //     }
  //   }).catchError((e) {
  //     emit(SignUpErrorState(e.toString()));
  //   });
  // }
  //
  // Future<void> resetPass({required String email}) async {
  //   emit(RestPassLoadingState());
  //   _api.postData(
  //     ApiNames.resetPassword,
  //     body: {'email': email},
  //   ).then((value) {
  //     final data = value.data;
  //
  //     if (value.statusCode == 200) {
  //       emit(RestPassSuccessState(data['data']['status']));
  //     } else if (value.statusCode == 404) {
  //       emit(LoginErrorState(data['message']['errors'][0]));
  //     } else {
  //       emit(RestPassErrorState('Server Error'));
  //     }
  //   }).catchError((e) {
  //     emit(RestPassErrorState(e.toString()));
  //   });
  // }
}
