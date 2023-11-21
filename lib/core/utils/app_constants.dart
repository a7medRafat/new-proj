abstract class Connection {
  Connection._();
  static const base = 'kabret.info/jai/public';
  static const baseURL = 'http://$base/';
  static const storage = '${baseURL}uploads/labs/';
  static const apiURL = '${baseURL}api/v1/client/';
  static const apiPassword = '#as@\$#\$@as#';
}

class AppConstants {
  static const String APP_NAME = 'Jai';
  static const String THEME = 'theme';
  static String? LANGUAGE;
}

class ApiNames {
  ///======================== Auth ========================///
  static const String login = 'login';
  static const String register = 'register';
  static const String resetPassword = 'reset-password';
  static const String logout = 'logout';
  static const String verifyOTP = 'verifyAccount';
  static const String resendOTP = 'resendVerifiyOtp';
  static const String getProfile = 'getProfile';

  ///======================= Payment =======================///
  static const String stripe = 'payment_intents';
}
