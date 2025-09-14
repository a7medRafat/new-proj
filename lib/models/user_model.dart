import 'package:jai/core/utils/app_constants.dart';
import 'package:quiver/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserModel {
  int? id;
  String? name;
  String? email;
  String? country;
  String? phone;
  String? image;
  int? status;
  String? address;
  String? lat;
  String? lng;
  int? gender;
  String? birthDate;
  String? verifyPhone;

  UserModel(
      {this.id,
      this.name,
      this.email,
      this.country,
      this.phone,
      this.image,
      this.status,
      this.address,
      this.lat,
      this.lng,
      this.gender,
      this.birthDate,
      this.verifyPhone});

  UserModel.fromJson(Map<String, dynamic> json, {String? token}) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    country = json['country'];
    phone = json['phone'];
    image = json['image'];
    status = json['status'];
    address = json['address'];
    lat = json['lat'];
    lng = json['lng'];
    gender = json['gender'];
    birthDate = json['birth_date'];
    verifyPhone = json['verify_phone'];

    if (isNotBlank(token)) saveToken('Bearer $token');
  }

  static Future<String?> get getToken async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getString(AppConstants.TOKEN);
  }

  static Future<bool> get isLoggedIn async => await getToken != null;

  static Future<void> saveToken(String token) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setString(AppConstants.TOKEN, token);
  }
  static Future<bool> get isGuestMode async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(AppConstants.IS_GUEST_KEY) ?? false;
}
static Future<void> saveIsGuestMode(bool isGuest) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(AppConstants.IS_GUEST_KEY, isGuest);
}


  static Future<void> removeUserData() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.remove(AppConstants.TOKEN);
    // preferences.remove(AppConstants.userLocationLatitudeKey);
    // preferences.remove(AppConstants.userLocationLongitudeKey);
  }
}
