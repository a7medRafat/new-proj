import 'package:jai/models/user_model.dart';

abstract class AuthStates {}

class AuthInitState extends AuthStates {}

class LoginSuccessState extends AuthStates {
  LoginSuccessState({required this.message});
  String message;
}

class LoginErrorState extends AuthStates {
  LoginErrorState(this.message);
  String message;
}

class LoginLoadingState extends AuthStates {}

class RegisterSuccessState extends AuthStates {
  RegisterSuccessState({required this.message});
  String message;
}

class RegisterErrorState extends AuthStates {
  RegisterErrorState(this.message);
  String message;
}

class RegisterLoadingState extends AuthStates {}

class ResendOtpSuccessState extends AuthStates {
  ResendOtpSuccessState(this.message);
  String message;
}

class ResendOtpErrorState extends AuthStates {
  ResendOtpErrorState(this.message);
  String message;
}

class ResendOtpLoadingState extends AuthStates {}

class VerifyOtpSuccessState extends AuthStates {}

class VerifyOtpErrorState extends AuthStates {
  VerifyOtpErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class VerifyOtpLoadingState extends AuthStates {}

class LogoutSuccessState extends AuthStates {
  LogoutSuccessState(this.message);
  String message;
}

class LogoutErrorState extends AuthStates {
  LogoutErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class LogoutLoadingState extends AuthStates {}

class DeleteAccountSuccessState extends AuthStates {
  DeleteAccountSuccessState(this.message);
  String message;
}

class DeleteAccountErrorState extends AuthStates {
  DeleteAccountErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteAccountLoadingState extends AuthStates {}

class GetProfileSuccessState extends AuthStates {
  GetProfileSuccessState({required this.userModel});

  final UserModel? userModel;
}

class GetProfileErrorState extends AuthStates {
  GetProfileErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetProfileLoadingState extends AuthStates {}

class UpdateProfileSuccessState extends AuthStates {}

class UpdateProfileErrorState extends AuthStates {
  UpdateProfileErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class UpdateProfileLoadingState extends AuthStates {}

class UpdateFCMSuccessState extends AuthStates {}

class UpdateFCMErrorState extends AuthStates {
  UpdateFCMErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class UpdateFCMLoadingState extends AuthStates {}

class ContactUsSuccessState extends AuthStates {
  ContactUsSuccessState({required this.message});
  String message;
}

class ContactUsErrorState extends AuthStates {
  ContactUsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class ContactUsLoadingState extends AuthStates {}
