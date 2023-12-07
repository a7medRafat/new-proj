import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/on_boarding/on_boarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkNavigation();
    _getData();
  }

  _getData() async {
    final GeneralCubit cubit = GeneralCubit.get(context);

    cubit.getSettings();
  }

  _checkNavigation() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    final onBoardingViewed =
        sharedPreferences.getBool('on_boarding_viewed') ?? false;

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushAndRemoveUntil(
          context,
          CupertinoPageRoute(
              builder: (context) => onBoardingViewed
                  ? const LoginScreen()
                  : const OnBoardingScreen()),
          (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    AppConstants.LANGUAGE = context.locale.languageCode;
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        body: Center(
          child: SvgPicture.asset('splash'.toSvg),
        ),
      ),
    );
  }
}
