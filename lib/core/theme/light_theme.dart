import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';

class LightAppTheme {
  static ThemeData get() {
    final primaryColor = const Color(0xFF1E3B4B);
    final secondaryColor = const Color(0xFFEB1700);
    final errorColor = const Color(0xFFDB1D1D);

    return ThemeData(
      brightness: Brightness.light,
      fontFamily: 'STC',
      scaffoldBackgroundColor: const Color(0xFFF4F4F4),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      shadowColor: const Color(0xFF000000),
      cardColor: const Color(0xFFFFFFFF),
      disabledColor: const Color(0xFF797979),
      primaryColor: primaryColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        surface: const Color(0xFFE8EBEC),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFCCD2E3),
        thickness: 0.2,
      ),
      textTheme: TextTheme(
        bodySmall: TextStyle(color: secondaryColor),
        bodyMedium: TextStyle(color: const Color(0xFFB4B4B4)),
        bodyLarge: TextStyle(color: const Color(0xFF474749)),
        displaySmall: TextStyle(color: Colors.white),
        displayMedium: TextStyle(color: const Color(0xFF797979)),
        displayLarge: TextStyle(color: const Color(0xFFF9B9B3)),
        headlineSmall: TextStyle(color: const Color(0xFFF25822)),
        labelSmall: TextStyle(color: const Color(0xFF97AABD)),
        labelMedium: TextStyle(color: secondaryColor),
        headlineMedium: TextStyle(color: const Color(0xFF00ADAB)),
        headlineLarge: TextStyle(color: const Color(0xFFFFC10E)),
        labelLarge: TextStyle(color: primaryColor),
      ),
      timePickerTheme: _timePickerTheme(),
      inputDecorationTheme: _inputDecorationTheme(),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      }),
    );
  }

  static TimePickerThemeData _timePickerTheme() {
    return TimePickerThemeData(
      backgroundColor: Colors.white,
      hourMinuteShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      dayPeriodColor: _timePickerDayPeriodColor(),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      dayPeriodTextColor: _timePickerDayPeriodTextColor(),
      dayPeriodShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      hourMinuteColor: const Color(0xFFF6F6F6),
      hourMinuteTextColor: const Color(0xFF754C24),
      dialHandColor: const Color(0xFF754C24),
      dialBackgroundColor: const Color(0xFFF6F6F6),
      hourMinuteTextStyle:
          const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      dayPeriodTextStyle: const TextStyle(
          color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold),
      helpTextStyle: const TextStyle(
          fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF797979)),
      inputDecorationTheme:
          const InputDecorationTheme(border: InputBorder.none),
      dialTextColor: const Color(0xFFFFFFFF),
      entryModeIconColor: const Color(0xFF754C24),
      confirmButtonStyle: _confirmButtonStyle(),
    );
  }

  static WidgetStateColor _timePickerDayPeriodColor() {
    return WidgetStateColor.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? const Color(0xFFFBB040)
            : Colors.white);
  }

  static WidgetStateColor _timePickerDayPeriodTextColor() {
    return WidgetStateColor.resolveWith((states) =>
        states.contains(WidgetState.selected)
            ? const Color(0xFF754C24)
            : const Color(0xFF797979));
  }

  static ButtonStyle _confirmButtonStyle() {
    return const ButtonStyle(
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(vertical: 16, horizontal: 50),
      ),
      backgroundColor: WidgetStatePropertyAll<Color>(Color(0xFF754C24)),
      shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
        RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10))),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(
        TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 14,
            fontWeight: FontWeight.w700),
      ),
    );
  }

  static InputDecorationTheme _inputDecorationTheme() {
    return const InputDecorationTheme(
      isDense: true,
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFD90505)),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFD90505)),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      contentPadding: EdgeInsets.only(right: 16, left: 10, top: 10, bottom: 10),
      errorStyle:
          TextStyle(color: Color(0xFFD90505), fontWeight: FontWeight.w700),
      hintStyle:
          TextStyle(color: Color(0xFFA6A6A6), fontWeight: FontWeight.w400),
    );
  }
}
