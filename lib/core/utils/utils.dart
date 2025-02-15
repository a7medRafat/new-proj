import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:logger/logger.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class Utils {
  static Logger logger = Logger();
  static num getSpacing(BuildContext context, num cardWidth,
      {bool cardsNumber = false}) {
    final width = (MediaQuery.sizeOf(context).width - 32);
    final numberOfCards = (width / cardWidth).floor();
    if (cardsNumber) return numberOfCards;
    final decimal = ((width / cardWidth) - numberOfCards) * 100;
    final spacing = decimal / (numberOfCards);
    return spacing;
  }

  formaterDoubleToInteger(num value) {
    final str = value.toString();
    return int.parse(str.replaceAll('.', '00'));
  }

  static double calculateDistance({
    required String myLat,
    required String myLng,
    required String branchLat,
    required String branchLng,
  }) {
    try {
      return Geolocator.distanceBetween(
            double.parse(myLat),
            double.parse(myLng),
            double.parse(branchLat),
            double.parse(branchLng),
          ) /
          1000; // Convert meters to km
    } catch (e) {
      print("Error parsing coordinates: $e");
      return 0.0; // Return 0 if parsing fails
    }
  }

  static double getZoomLevel(double distanceInKm) {
    if (distanceInKm <= 1) {
      return 16;
    } else if (distanceInKm <= 5) {
      return 14;
    } else if (distanceInKm <= 10) {
      return 11;
    } else if (distanceInKm <= 50) {
      return 9;
    } else if (distanceInKm <= 200) {
      return 6;
    } else if (distanceInKm <= 500) {
      return 4;
    } else {
      return 3;
    }
  }

  static String starConvert(String number) {
    return '*' * (number.length - 4) + number.substring(number.length - 4);
  }

  static String getProcessingTimeText(
      int? processingTime, BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    if (isArabic) {
      if (processingTime == 1) {
        return '$processingTime ${tr('minute')}';
      } else if (processingTime == 2) {
        return tr('dual_minute');
      } else if ((processingTime ?? 0) > 2 && (processingTime ?? 0) < 11) {
        return '$processingTime ${tr('minutes')}';
      } else {
        return '$processingTime ${tr('minute')}';
      }
    } else {
      return '$processingTime ${processingTime == 1 ? tr('minute') : tr('minutes')}';
    }
  }

  static String? getMessageValue(Map<String, dynamic> data) {
    final message = data.toString();
    int colonIndex = message.indexOf(':');
    if (colonIndex != -1) {
      String valueSubstring = message.substring(colonIndex + 1);

      int startIndex = valueSubstring.indexOf('[') + 1;
      int endIndex = valueSubstring.indexOf(']');

      String firstValue = valueSubstring.substring(startIndex, endIndex).trim();

      return firstValue;
    } else {
      return null;
    }
  }

  static Future<String?> getLocationName(
      double latitude, double longitude) async {
    try {
      final placeMarks = await placemarkFromCoordinates(latitude, longitude);

      if (placeMarks.isNotEmpty) {
        final placeMark = placeMarks.first;

        final subLocality = placeMark.subLocality?.trim() ?? '';
        final locality = placeMark.locality?.trim() ?? '';
        final street = placeMark.street?.trim() ?? '';
        final country = placeMark.country?.trim() ?? '';

        String location = '';
        if (subLocality.isNotEmpty) location += '$subLocality, ';
        if (locality.isNotEmpty) location += '$locality, ';
        if (street.isNotEmpty) location += '$street, ';
        if (country.isNotEmpty) location += country;

        return location.isNotEmpty
            ? location.trim().replaceAll(RegExp(r',\s*$'), '')
            : "Unknown location";
      }

      return "Unknown location";
    } catch (e) {
      logger.d('Error fetching location name: $e');
      return null;
    }
  }

  static bool isTimeExceeded(
      {required DateTime? savedTime, required int? holdTime}) {
    if (savedTime == null) return true;
    final difference = DateTime.now().difference(savedTime);
    return difference.inMinutes > (holdTime ?? 3);
  }
}

extension ListExtension<T> on List<T>? {
  bool isNullOrEmpty() => this == null || this!.isEmpty;
}

extension StringExtension on String? {
  bool isNullOrEmpty() => this == null || this == "";
}

extension MapExtension<K, V> on Map<K, V>? {
  bool isNullOrEmpty() => this == null || this!.isEmpty;
}

extension ImagePath on String {
  String get toPng => 'assets/images/$this.webp';
  String get toJpg => 'assets/images/$this.jpg';
  String get toSvg => 'assets/svg/$this.svg';
}

extension ImageExtension on num {
  int cacheSize(BuildContext context) {
    return (this * MediaQuery.of(context).devicePixelRatio).round();
  }
}

class PhoneChecker {
  static bool isNotValid(String phone) {
    return !RegExp(r"^0?5[0-9]{8}$").hasMatch(phone);
  }
}

DateTime? currentBackPressTime;

Future<bool> onWillPop() {
  DateTime now = DateTime.now();
  if (currentBackPressTime == null ||
      now.difference(currentBackPressTime ?? now) >
          const Duration(seconds: 2)) {
    currentBackPressTime = now;
    Fluttertoast.showToast(msg: tr('tab_again_leave'));
    return Future.value(false);
  }
  return Future.value(true);
}

// Future<String> getShortenedMapLink(String link) async {
//   final _api = DioHelper.instance;
//
//   String apiUrl =
//       'https://www.googleapis.com/urlshortener/v1/url?key=YOUR_API_KEY';
//   Map<String, String> headers = {'Content-Type': 'application/json'};
//   String body = json.encode({'longUrl': link});
//
//   // Make the HTTP POST request to shorten the URL
//   var response = await http.post(apiUrl, headers: headers, body: body);
//
//   // Parse the response to extract the shortened URL
//   if (response.statusCode == 200) {
//     Map<String, dynamic> data = json.decode(response.body);
//     return data['id'];
//   } else {
//     throw Exception('Failed to shorten URL');
//   }
// }

Future<void> takeAndShareScreenshot(
    {required BuildContext context,
    required Widget child,
    required String link,
    required ScreenshotController screenshotController}) async {
  try {
    ///
    /// Step 1: Create Long widget using Column.
    ///
    final cubit = LocationCubit.get(context);

    // var myLongWidget = Builder(builder: (context) {
    //   return MediaQuery(
    //     data: const MediaQueryData(),
    //     child: child,
    //   );
    // });

    var myLongWidget = Builder(builder: (context) {
      return MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: Directionality.of(context),
          child: child,
        ),
      );
    });

    ///
    /// Step 2:
    ///    Use `captureFromLongWidget` function for taking screenshot.
    ///
    screenshotController
        .captureFromLongWidget(
            InheritedTheme.captureAll(
              context,
              Material(
                  child: Directionality(
                textDirection: Directionality.of(context),
                child: myLongWidget,
              )),
            ),
            pixelRatio: 2,
            delay: const Duration(milliseconds: 100),
            context: context,

            ///
            /// Additionally you can define constraint for your image.
            ///
            constraints: const BoxConstraints(
              // maxHeight: 1000,
              maxWidth: 600,
            ))
        .then((capturedImage) async {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/image.png').create();
      await imagePath.writeAsBytes(capturedImage);

      //     /// Share Plugin
      link = await cubit.getShortMapLink(link);
      await Share.shareXFiles([XFile(imagePath.path)], text: link);
    }).onError((error, stackTrace) {
      debugPrint('$error $stackTrace');
    });
  } catch (e, s) {
    debugPrint(e.toString());
    debugPrint(s.toString());
  }
}

class CardView {
  static MFCardViewStyle cardViewStyle() {
    MFCardViewStyle cardViewStyle = MFCardViewStyle();
    cardViewStyle.cardHeight = 200;
    cardViewStyle.hideCardIcons = false;
    cardViewStyle.input?.inputMargin = 5;
    cardViewStyle.label?.fontFamily = MFFontFamily.SansSerif;
    cardViewStyle.label?.display = true;
    cardViewStyle.input?.fontFamily = MFFontFamily.SansSerif;
    cardViewStyle.label?.fontWeight = MFFontWeight.Medium;
    return cardViewStyle;
  }
}
