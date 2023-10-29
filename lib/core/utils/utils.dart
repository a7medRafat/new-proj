import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Utils {
  static num getSpacing(BuildContext context, num cardWidth,
      {bool cardsNumber = false}) {
    final width = (MediaQuery.of(context).size.width - 32);
    final numberOfCards = (width / cardWidth).floor();
    if (cardsNumber) return numberOfCards;
    final decimal = ((width / cardWidth) - numberOfCards) * 100;
    final spacing = decimal / (numberOfCards);
    return spacing;
  }
}

extension EmptySpace on num {
  SizedBox get ph => SizedBox(height: toDouble());
  SizedBox get pw => SizedBox(width: toDouble());
}

extension ImagePath on String {
  String get toImage => 'assets/images/$this.png';
  String get toJpg => 'assets/images/$this.jpg';
  String get toSvg => 'assets/svg/$this.svg';
}

class EmailChecker {
  static bool isNotValid(String email) {
    return !RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
  }
}

class PhoneChecker {
  static bool isNotValid(String phone) {
    return !RegExp(r"^01[0125][0-9]{8}$").hasMatch(phone);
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
