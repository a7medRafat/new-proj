import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void showCustomSnackBar(String message, BuildContext context,
    {bool isToast = false, bool isError = true, double bottomPadding = 10}) {
  if (isToast) {
    Fluttertoast.showToast(
      msg: message,
      gravity: ToastGravity.CENTER,
      backgroundColor: isError ? Colors.red : Colors.green,
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      shape: const StadiumBorder(),
      margin: EdgeInsets.only(right: 10, left: 10, bottom: bottomPadding),
      content: Text(
        message,
        style: const TextStyle(fontSize: 12),
      ),
      duration: const Duration(seconds: 2),
    ));
  }
}
