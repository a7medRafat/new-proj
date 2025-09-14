import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';
import 'package:quiver/strings.dart';

import 'auth_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitState());

  final _api = DioHelper.instance;

  static AuthCubit get(context) => BlocProvider.of(context);
  final logger = Logger();
  UserModel? currentUser;

  Future<String?> getFCMToken() async {
    String? fcmToken;
    FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    await firebaseMessaging.getToken().then((token) {
      fcmToken = token;
    });
    return fcmToken;
  }

  Future<void> signup({
    required String phone,
    String? name,
    String? birthDate,
    String? lang,
    int? gender,
    bool isRegistration = false,
  }) async {
    emit(RegisterLoadingState());
    if (phone.startsWith('0')) {
      phone = phone.replaceFirst('0', '');
    }
    await _api.postData(
      ApiNames.login,
      body: {
        'phone': '966$phone',
        if (isRegistration) ...{
          'name': name,
          'birth_date': birthDate,
          'gender': gender,
        },
        'is_registration': isRegistration,
        'locale': lang,
      },
    ).then((value) async {
      final data = value.data;
      String? message = data['message'];
      switch (value.statusCode) {
        case 200:
          emit(RegisterSuccessState(
            message: message ?? "",
          ));
          break;
        case 404:
        case 422:
          emit(RegisterErrorState(message ?? tr('server_error')));
          break;
        default:
          emit(RegisterErrorState(message ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(RegisterErrorState(e.toString()));
    });
  }

  Future<void> login({
    required String phone,
    String? name,
    String? birthDate,
    int? gender,
    bool isRegistration = false,
  }) async {
    emit(LoginLoadingState());
    if (phone.startsWith('0')) {
      phone = phone.replaceFirst('0', '');
    }
    await _api.postData(
      ApiNames.login,
      body: {
        'phone': '966$phone',
        if (isRegistration) ...{
          'name': name,
          'birth_date': birthDate,
          'gender': gender,
        },
        'is_registration': isRegistration,
      },
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(LoginSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404 || value.statusCode == 422) {
        emit(RegisterErrorState(data['message'] ?? tr('server_error')));
      } else {
        if (data['message'] != null) {
          emit(LoginErrorState('${data['message']}'));
        } else {
          emit(LoginErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(LoginErrorState(e.toString()));
    });
  }

  Future<void> verifyOtp({
    required String otp,
    required String phone,
  }) async {
    emit(VerifyOtpLoadingState());
    await _api.postData(
      ApiNames.verifyOTP,
      body: {
        'otp': otp,
        'phone': '966$phone',
        'fcm_token': await getFCMToken()
      },
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        await UserModel.saveIsGuestMode(false);
        currentUser =
            UserModel.fromJson(data['client'], token: data[AppConstants.TOKEN]);
        emit(VerifyOtpSuccessState());
      } else if (value.statusCode == 429) {
        emit(
            VerifyOtpErrorState(data['message'], statusCode: value.statusCode));
      } else {
        emit(VerifyOtpErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(VerifyOtpErrorState(e.toString()));
    });
  }

  Future<void> resendOtp({
    required String phone,
  }) async {
    emit(ResendOtpLoadingState());
    await _api.postData(
      ApiNames.resendOTP,
      body: {
        'phone': '966$phone',
      },
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ResendOtpSuccessState(data['message']));
      } else {
        emit(ResendOtpErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(ResendOtpErrorState(e.toString()));
    });
  }

  Future<void> contactUs({
    required String phone,
    required String name,
    required String problem,
    required String subject,
  }) async {
    emit(ContactUsLoadingState());
    if (phone.startsWith('0')) {
      phone = phone.replaceFirst('0', '');
    }
    await _api.postData(
      ApiNames.contactUs,
      body: {
        'phone': '966$phone',
        'name': name,
        'subject': subject,
        'message': problem,
      },
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ContactUsSuccessState(message: tr('problem_successfully_sent')));
      } else if (value.statusCode == 404) {
        emit(ContactUsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(ContactUsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(ContactUsErrorState('${data['message']}'));
        } else {
          emit(ContactUsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(ContactUsErrorState(e.toString()));
    });
  }

  Future<void> getProfile() async {
    emit(GetProfileLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.getProfile,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200) {
        currentUser = UserModel.fromJson(data['client']);
        final String fcmToken = await getFCMToken() ?? '';
        updateFCM(fcmToken);

        emit(GetProfileSuccessState(userModel: currentUser));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(GetProfileErrorState(data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetProfileErrorState(e.toString()));
    });
  }

  Future<void> updateProfile(
      {String? phone,
      String? name,
      String? birthDate,
      String? lang,
      int? gender}) async {
    emit(UpdateProfileLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(ApiNames.updateProfile,
            body: {
              if (isNotBlank(phone)) 'phone': '966$phone',
              if (isNotBlank(name)) 'name': name,
              if (isNotBlank(birthDate)) 'birth_date': birthDate,
              if (isNotBlank(lang)) 'locale': lang,
              if (gender != null) 'gender': gender,
            },
            token: token)
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        currentUser = UserModel.fromJson(data['client']);

        emit(UpdateProfileSuccessState());
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(UpdateProfileErrorState(data['errors'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(UpdateProfileErrorState(e.toString()));
    });
  }

  Future<void> updateLang({String? lang}) async {
    emit(UpdateProfileLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(ApiNames.updateLanguage,
            body: {
              'lang': lang,
            },
            token: token)
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        currentUser = UserModel.fromJson(data['client']);

        emit(UpdateProfileSuccessState());
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(UpdateProfileErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(UpdateProfileErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(UpdateProfileErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(UpdateProfileErrorState('${data['message']}'));
        } else {
          emit(UpdateProfileErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(UpdateProfileErrorState(e.toString()));
    });
  }

  Future<void> updateFCM(String fcmToken) async {
    emit(UpdateFCMLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(ApiNames.updateFCM,
            body: {'fcm_token': fcmToken}, token: token)
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(UpdateFCMSuccessState());
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(
            UpdateFCMErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(UpdateFCMErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(UpdateFCMErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(UpdateFCMErrorState('${data['message']}'));
        } else {
          emit(UpdateFCMErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(UpdateFCMErrorState(e.toString()));
    });
  }

  Future<void> logout() async {
    emit(LogoutLoadingState());
    final token = await UserModel.getToken;

    currentUser = null;
    UserModel.removeUserData();

    await _api.postData(
      ApiNames.logout,
      token: token,
      body: {'fcm_token': null},
    ).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(LogoutSuccessState(data['message']));
      } else if (value.statusCode == 401) {
        emit(LogoutErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(LogoutErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(LogoutErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(LogoutErrorState('${data['message']}'));
        } else {
          emit(LogoutErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(LogoutErrorState(e.toString()));
    });
  }

  Future<void> deleteAccount() async {
    emit(DeleteAccountLoadingState());
    final token = await UserModel.getToken;

    currentUser = null;

    await _api
        .getData(
      ApiNames.deleteAccount,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(DeleteAccountSuccessState(data['message']));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(DeleteAccountErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteAccountErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(DeleteAccountErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteAccountErrorState('${data['message']}'));
        } else {
          emit(DeleteAccountErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(DeleteAccountErrorState(e.toString()));
    });
  }

  Future<void> loginGuestFlow() async {
    emit(LoginLoadingState());
    try {
      // Step 1: call login (OTP request)
      await _api.postData(
        ApiNames.login,
        body: {
          'phone': '966400040004',
          'is_registration': false,
        },
      );

      // Step 2: directly verify (OTP)
      final verifyResponse = await _api.postData(
        ApiNames.verifyOTP,
        body: {
          'otp': '0000', // أو otp اللي الباك يقبله كـ Guest
          'phone': '966400040004',
          'fcm_token': await getFCMToken(),
        },
      );

      final data = verifyResponse.data;
      if (verifyResponse.statusCode == 200 && data['status']) {
        await UserModel.saveIsGuestMode(true);
        currentUser = UserModel.fromJson(
          data['client'],
          token: data[AppConstants.TOKEN],
        );

        emit(GetProfileSuccessState(userModel: currentUser));
      } else {
        emit(LoginErrorState(data['message'] ?? tr('server_error')));
      }
    } catch (e, s) {
      logger.e('Guest login error: $e', error: e, stackTrace: s);
      emit(LoginErrorState(e.toString()));
    }
  }
}
