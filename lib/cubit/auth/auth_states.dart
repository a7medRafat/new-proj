abstract class AuthStates {}

class AuthInitState extends AuthStates {}

class LoginSuccessState extends AuthStates {
  LoginSuccessState({required this.message, required this.token});
  String message;
  String token;
}

class LoginErrorState extends AuthStates {
  LoginErrorState(this.error);
  String error;
}

class LoginLoadingState extends AuthStates {}

class SignUpSuccessState extends AuthStates {
  SignUpSuccessState(this.message);
  String message;
}

class SignUpErrorState extends AuthStates {
  SignUpErrorState(this.error);
  String error;
}

class SignUpLoadingState extends AuthStates {}

class RestPassSuccessState extends AuthStates {
  RestPassSuccessState(this.message);
  String message;
}

class RestPassErrorState extends AuthStates {
  RestPassErrorState(this.error);
  String error;
}

class RestPassLoadingState extends AuthStates {}
