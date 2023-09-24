// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:dio/dio.dart';
export 'package:provider/provider.dart';

class AppProvider extends ChangeNotifier {
  AppProvider() {
    _loadCurrentTheme();
  }

  bool _darkTheme = true;
  bool get darkTheme => _darkTheme;

  // Future<String?> getFCMToken() async {
  //   String? fcmToken;
  // FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  //   await firebaseMessaging.getToken().then((token) {
  //     fcmToken = token;
  //   });
  //   return fcmToken;
  // }

  void toggleTheme() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    _darkTheme = !_darkTheme;
    sharedPreferences.setBool(AppConstants.THEME, _darkTheme);
    notifyListeners();
  }

  void _loadCurrentTheme() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    _darkTheme = sharedPreferences.getBool(AppConstants.THEME) ?? true;
    notifyListeners();
  }
}
