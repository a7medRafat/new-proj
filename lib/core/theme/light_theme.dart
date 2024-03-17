import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class LightAppTheme {
  static ThemeData get() {
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: 'STC',
      scaffoldBackgroundColor: const Color(0xFFF9F9F9),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      shadowColor: const Color(0xFF000000),
      cardColor: const Color(0xFFFFFFFF),
      disabledColor: const Color(0xFF797979),
      primaryColor: const Color(0xFF1E3B4B),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF1E3B4B),
        secondary: Color(0xFFEB1700),
        error: Color(0xFFDB1D1D),
        background: Color(0xFFE8EBEC),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFCCD2E3),
        thickness: 0.2,
      ),
      textTheme: const TextTheme(
        bodySmall: TextStyle(
          color: Color(0xFFEB1700),
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFB4B4B4),
        ),
        bodyLarge: TextStyle(
          color: Color(0xFF474749),
        ),
        displaySmall: TextStyle(
          color: Color(0xFFFFFFFF),
        ),
        displayMedium: TextStyle(
          color: Color(0xFF797979),
        ),
        displayLarge: TextStyle(
          color: Color(0xFFF9B9B3),
        ),
        headlineSmall: TextStyle(
          color: Color(0xFFF25822),
        ),
        labelSmall: TextStyle(
          color: Color(0xFF97AABD),
        ),
        labelMedium: TextStyle(
          color: Color(0xFFEB1700),
        ),
        headlineMedium: TextStyle(
          color: Color(0xFF00ADAB),
        ),
        headlineLarge: TextStyle(
          color: Color(0xFFFFC10E),
        ),
        labelLarge: TextStyle(
          color: Color(0xFF1E3B4B),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Colors.white,
        hourMinuteShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        dayPeriodColor: MaterialStateColor.resolveWith(
          (states) => states.contains(MaterialState.selected)
              ? const Color(0xFFFBB040)
              : Colors.white,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        dayPeriodTextColor: MaterialStateColor.resolveWith(
          (states) => states.contains(MaterialState.selected)
              ? const Color(0xFF754C24)
              : const Color(0xFF797979),
        ),
        dayPeriodShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        hourMinuteColor: MaterialStateColor.resolveWith((states) =>
            states.contains(MaterialState.selected)
                ? const Color(0xFFF6F6F6)
                : const Color(0xFFF6F6F6)),
        hourMinuteTextColor: MaterialStateColor.resolveWith(
          (states) => states.contains(MaterialState.selected)
              ? const Color(0xFF754C24)
              : const Color(0xFF000000),
        ),
        dialHandColor: const Color(0xFF754C24),
        dialBackgroundColor: const Color(0xFFF6F6F6),
        hourMinuteTextStyle:
            const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        dayPeriodTextStyle: const TextStyle(
            color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold),
        helpTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF797979),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(0),
        ),
        dialTextColor: MaterialStateColor.resolveWith((states) =>
            states.contains(MaterialState.selected)
                ? const Color(0xFFFFFFFF)
                : const Color(0xFF4B4B4B)),
        entryModeIconColor: const Color(0xFF754C24),
        confirmButtonStyle: const ButtonStyle(
          padding: MaterialStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(vertical: 16, horizontal: 50),
          ),
          backgroundColor: MaterialStatePropertyAll<Color>(Color(0xFF754C24)),
          shape: MaterialStatePropertyAll<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          textStyle: MaterialStatePropertyAll<TextStyle>(
            TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xFFD90505),
          ),
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xFFD90505),
          ),
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        contentPadding:
            EdgeInsets.only(right: 16, left: 10, top: 10, bottom: 10),
        // constraints: BoxConstraints(
        //   minHeight: 50.0,
        //   maxHeight: 70.0,
        // ),
        errorStyle: TextStyle(
          color: Color(0xFFD90505),
          fontSize: Dimensions.FONT_SIZE_SMALL,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: TextStyle(
          color: Color(0xFFA6A6A6),
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          fontWeight: FontWeight.w400,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      }),
    );
  }
}
