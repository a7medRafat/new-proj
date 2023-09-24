String baseUrl = 'https://link-url/api/';
String baseUrlStripe = 'https://api.stripe.com/v1/';

class ApiNames {
  ///======================== Auth ========================///
  static const String login = 'login';
  static const String register = 'register';
  static const String resetPassword = 'reset-password';
  static const String logout = 'logout';

  ///======================= Payment =======================///
  static const String stripe = 'payment_intents';
}
