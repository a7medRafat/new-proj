import 'package:double_back_to_close_app/double_back_to_close_app.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CustomDoubleBackToClose extends StatelessWidget {
  const CustomDoubleBackToClose({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DoubleBackToCloseApp(
      snackBar: SnackBar(
        backgroundColor: Theme.of(context).primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
        width: 200,
        content: Text(
          tr('tab_again_leave'),
          textAlign: TextAlign.center,
        ),
        duration: const Duration(seconds: 2),
      ),
      child: child,
    );
  }
}
