abstract class AuthStates {}

class AuthInitState extends AuthStates {}

class LoginSuccessState extends AuthStates {
  LoginSuccessState({required this.message});
  String message;
}

class LoginErrorState extends AuthStates {
  LoginErrorState(this.error);
  String error;
}

class LoginLoadingState extends AuthStates {}

class RegisterSuccessState extends AuthStates {
  RegisterSuccessState({required this.message});
  String message;
}

class RegisterErrorState extends AuthStates {
  RegisterErrorState(this.error);
  String error;
}

class RegisterLoadingState extends AuthStates {}

class ResendOtpSuccessState extends AuthStates {
  ResendOtpSuccessState(this.message);
  String message;
}

class ResendOtpErrorState extends AuthStates {
  ResendOtpErrorState(this.error);
  String error;
}

class ResendOtpLoadingState extends AuthStates {}

class VerifyOtpSuccessState extends AuthStates {}

class VerifyOtpErrorState extends AuthStates {
  VerifyOtpErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class VerifyOtpLoadingState extends AuthStates {}

class LogoutSuccessState extends AuthStates {
  LogoutSuccessState(this.message);
  String message;
}

class LogoutErrorState extends AuthStates {
  LogoutErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class LogoutLoadingState extends AuthStates {}

class DeleteAccountSuccessState extends AuthStates {
  DeleteAccountSuccessState(this.message);
  String message;
}

class DeleteAccountErrorState extends AuthStates {
  DeleteAccountErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class DeleteAccountLoadingState extends AuthStates {}

class GetProfileSuccessState extends AuthStates {}

class GetProfileErrorState extends AuthStates {
  GetProfileErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class GetProfileLoadingState extends AuthStates {}

class UpdateProfileSuccessState extends AuthStates {}

class UpdateProfileErrorState extends AuthStates {
  UpdateProfileErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class UpdateProfileLoadingState extends AuthStates {}

class UpdateFCMSuccessState extends AuthStates {}

class UpdateFCMErrorState extends AuthStates {
  UpdateFCMErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class UpdateFCMLoadingState extends AuthStates {}

class ContactUsSuccessState extends AuthStates {
  ContactUsSuccessState({required this.message});
  String message;
}

class ContactUsErrorState extends AuthStates {
  ContactUsErrorState(this.error, {this.statusCode});
  String error;
  int? statusCode;
}

class ContactUsLoadingState extends AuthStates {}
