import 'package:flutter/material.dart';
import 'package:jai/core/utils/utils.dart';

TextStyle? getStatusTextStyle(BuildContext context, String status) {
  if (status == 'delivered' || status == 'done') {
    return Theme.of(context).textTheme.headlineMedium;
  } else if (status == 'canceled') {
    return Theme.of(context).textTheme.labelMedium;
  } else if (status == 'pending') {
    return Theme.of(context).textTheme.labelSmall;
  } else if (status == 'processing') {
    return Theme.of(context).textTheme.headlineSmall;
  } else if (status == 'not_attend' || status == 'ready') {
    return Theme.of(context).textTheme.headlineLarge;
  } else {
    return Theme.of(context).textTheme.headlineLarge;
  }
}

String getTableAsset(int membersNum) {
  if (membersNum == 1) {
    return 'table_1'.toSvg;
  } else if (membersNum == 2) {
    return 'table_2'.toSvg;
  } else if (membersNum == 3) {
    return 'table_3'.toSvg;
  } else if (membersNum == 4) {
    return 'table_4'.toSvg;
  } else if (membersNum == 5) {
    return 'table_5'.toSvg;
  }
  return 'table_6'.toSvg;
}
