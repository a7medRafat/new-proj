abstract class Connection {
  Connection._();
  static const base = 'sysysmex.dev.tqnia.me';
  static const baseURL = 'https://$base/';
  static const storage = '${baseURL}uploads/labs/';
  static const apiLabURL = '${baseURL}api/v1/';
  static const apiUserURL = '${baseURL}api/v1/user/';
}

class AppConstants {
  static const String APP_NAME = 'Sysmex Egypt';
  static const String THEME = 'theme';
}

class CartItem {
  static const String increment = 'Increment';
  static const String decrement = 'Decrement';
}
