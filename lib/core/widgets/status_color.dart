import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Color getStatusBorderOrderColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xffEB7500);
    case 2: // preparing   
      return Color(0xffEBC400 );
    case 3: //completed  
      return Color(0xff00CC29);
    case 4: // delivered 
      return Color(0xff00C0F5);
    case 5: // canceled  
      return Color(0xffEB2700);  
    default: // الحالات الأخرى
      return Colors.grey;
  }
}
Color getStatusOrderColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xff804000);
    case 2: // preparing   
      return Color(0xff786400);
    case 3: //completed  
      return Color(0xff008019);
    case 4: // delivered 
      return Color(0xff006480);
    case 5: // canceled  
      return Color(0xff801500);  
    default: // الحالات الأخرى
      return Colors.grey;
  }
}

Color getStatusReservationBorderColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xffEB7500);
    case 2: // completed
      return Color(0xff00CC29);
    case 3: // not attended
      return Color(0xFFF5CD05);
    case 4: // canceled
      return Color(0xffEB2700);
    default: // الحالات الأخرى
      return Colors.grey;
  }
}

Color getStatusReservationColor(int? statusId, BuildContext context) {
  switch (statusId) {
    case 1: // pending
      return Color(0xff804000);
    case 2: // completed
      return Color(0xff008019);
    case 3: // not attended
      return Color(0xffebc400);
    case 4: // canceled
      return Color(0xff801500);
    default: // الحالات الأخرى
      return Colors.grey;
  }
}

