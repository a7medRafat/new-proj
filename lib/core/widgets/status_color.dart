import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Color getStatusOrderColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xffeb7500);
    case 2: // preparing   
      return Color(0xffebc400);
    case 3: //completed  
      return Color(0xff00cc29);
    case 4: // delivered 
      return Color(0xff00c0f5);
    case 5: // canceled  
      return Color(0xffEB2700);  
    default: // الحالات الأخرى
      return Colors.grey;
  }
}

Color getStatusReservationColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xffeb7500);
    case 2: // completed
      return Color(0xff00cc29);
    case 3: // not attended
      return Color(0xffebc400);
    case 4: // canceled
      return Color(0xffeb2700);
    default: // الحالات الأخرى
      return Colors.grey;
  }
}