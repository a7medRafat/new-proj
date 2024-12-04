import 'package:jai/core/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel {
  int? id;
  String? phone;
  String? email;
  String? nameEn;
  int? acceptBookingDurationMinites;
  int? pointForOneRiyal;
  String? nameAr;
  String? noteEn;
  String? noteAr;
  String? termsEn;
  String? termsAr;
  String? addressEn;
  String? addressAr;
  String? whatsapp;
  String? facebook;
  String? twitter;
  String? linkedin;
  String? banner;
  String? image;
  String? video;
  String? addressLat;
  String? addressLong;
  bool? showDeleteAccount;
  bool? isOnMyWayVisible;
  int? holdMinutes;

  SettingsModel(
      {this.id,
      this.phone,
      this.email,
      this.nameEn,
      this.acceptBookingDurationMinites,
      this.pointForOneRiyal,
      this.nameAr,
      this.noteEn,
      this.noteAr,
      this.termsEn,
      this.termsAr,
      this.addressEn,
      this.addressAr,
      this.whatsapp,
      this.facebook,
      this.twitter,
      this.linkedin,
      this.banner,
      this.image,
      this.video,
      this.addressLat,
      this.addressLong,
      this.showDeleteAccount,
      this.isOnMyWayVisible});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    phone = json['phone'];
    email = json['email'];
    nameEn = json['name_en'];
    acceptBookingDurationMinites = json['accept_booking_duration_minites'];
    pointForOneRiyal = json['point_for_one_riyal'];
    nameAr = json['name_ar'];
    noteEn = json['note_en'];
    noteAr = json['note_ar'];
    termsEn = json['terms_conditions_en'];
    termsAr = json['terms_conditions_ar'];
    addressEn = json['address_en'];
    addressAr = json['address_ar'];
    whatsapp = json['whatsapp'];
    facebook = json['facebook'];
    twitter = json['twitter'];
    linkedin = json['linkedin'];
    banner = json['banner'];
    image = json['image'];
    video = json['video'];
    addressLat = json['address_lat'];
    addressLong = json['address_long'];
    showDeleteAccount = json['show_delete_account'];
    isOnMyWayVisible = json["on_my_way"];
    holdMinutes = json["hold_minutes"];
    saveData(isOnMyWayVisible == true, holdMinutes);
  }

  static Future<void> saveData(bool isOnMyWayVisible, int? holdMinutes) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setBool(AppConstants.onMyWayKey, isOnMyWayVisible);
    preferences.setInt(AppConstants.Hold_TIME_KEY, holdMinutes ?? 5);
  }
}
