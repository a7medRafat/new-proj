import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/auth/auth_states.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:pin_code_text_field/pin_code_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OTPScreen extends StatefulWidget {
  final String phone;
  const OTPScreen({super.key, required this.phone});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final TextEditingController _controller = TextEditingController();
  int pinLength = 4;
  bool hasError = false;
  // String? _smsCode;
  int _counter = 60;
  // final int _tries = 1;
  Timer? _timer;
  // bool isWidgetsEnable = true;

  // Future<int?> _getHoldTime() async {
  //   SharedPreferences preferences = await SharedPreferences.getInstance();
  //   int? holdTime = preferences.getInt(AppConstants.Hold_TIME_KEY);
  //   return holdTime;
  // }

  // DateTime? savedTime;
  // Future<DateTime?> _loadSavedTime() async {
  //   SharedPreferences preferences = await SharedPreferences.getInstance();
  //   int? savedTimestamp = preferences.getInt(AppConstants.OTP_SAVED_TIMER_KEY);
  //   if (savedTimestamp != null) {
  //     savedTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
  //     return savedTime;
  //   }
  //   return null;
  // }

  @override
  void initState() {
    super.initState();
    // _loadSavedTime();
    _setTimer();
  }

  String get formattedTime {
    int minutes = (_counter ~/ 60);
    int seconds = (_counter % 60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _saveCurrentTime() async {
    SharedPreferences preference = await SharedPreferences.getInstance();
    await preference.setInt(AppConstants.OTP_SAVED_TIMER_KEY,
        DateTime.now().millisecondsSinceEpoch);
  }

  _setTimer() async {
    _timer?.cancel();

    // int? holdTime = await _getHoldTime();

    // bool isTimeExceeded =
    //     Utils.isTimeExceeded(savedTime: savedTime, holdTime: holdTime);

    if (mounted) {
      setState(() {
        // if (isTimeExceeded) {
        _counter = 60;
        // } else {
        //   var remainingTime = DateTime.now().difference(savedTime!).inSeconds;
        //   _counter = remainingTime > 0 ? remainingTime : (holdTime! * 60);
        //   isWidgetsEnable = false;
        // }
      });
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_counter > 0) {
        setState(() {
          _counter--;
          // isWidgetsEnable = true;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: SvgPicture.asset(
            'arrow_back'.toSvg,
            matchTextDirection: true,
          ),
        ),
        title: Text(
          tr('confirm_phone'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.PADDING_SIZE_DEFAULT,
            vertical: Dimensions.PADDING_SIZE_LARGE),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'logo'.toSvg,
              color: Theme.of(context).colorScheme.secondary,
              height: 100,
              width: 65,
            ),
            const SizedBox(height: 25),
            Text(
              tr('otp'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 11),
            Text(
              tr(
                'otp_desc',
                namedArgs: {'phone': Utils.starConvert(widget.phone)},
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 25),
            Center(
              child: PinCodeTextField(
                autofocus: true,
                highlightAnimation: true,
                highlightColor: Theme.of(context).primaryColor,
                controller: _controller,
                defaultBorderColor: Colors.transparent,
                hasTextBorderColor: Theme.of(context).colorScheme.secondary,
                maxLength: pinLength,
                hasError: hasError,
                pinBoxColor: ColorsManager.scaffoldBackgroundColor,
                pinBoxRadius: 8,
                pinBoxBorderWidth: 1,
                onDone: (text) {
                  // if (isWidgetsEnable == false) {
                  // showCustomSnackBar(tr('otp_hold_time'), context,
                  // isError: true);
                  // return;
                  // }
                  // if (_tries == 4) {
                  //   Navigator.pop(context);
                  //   return;
                  // }
                  // _tries++;
                  setState(() {});
                  AuthCubit cubit = AuthCubit.get(context);
                  cubit.verifyOtp(otp: text, phone: widget.phone);
                },
                pinBoxWidth: 60.w,
                pinBoxHeight: 60.h,
                wrapAlignment: WrapAlignment.spaceBetween,
                pinTextStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                    fontWeight: FontWeight.w700),
                pinTextAnimatedSwitcherTransition:
                    ProvidedPinBoxTextAnimation.scalingTransition,
                pinTextAnimatedSwitcherDuration:
                    const Duration(milliseconds: 300),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(height: 16),
            BlocConsumer<AuthCubit, AuthStates>(
              listener: (context, state) {
                if (state is VerifyOtpSuccessState) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const NavScreen(),
                      ),
                      (route) => false);
                } else if (state is VerifyOtpErrorState) {
                  showCustomSnackBar(state.message, context, isError: true);
                  if (state.statusCode == 429) {
                    showCustomSnackBar(state.message, context, isError: true);
                    _saveCurrentTime();
                    Navigator.pop(context);
                    return;
                  }
                }
              },
              builder: (context, state) {
                AuthCubit cubit = AuthCubit.get(context);

                if (state is VerifyOtpLoadingState) {
                  return const AppProgressBar();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CustomButton(
                      onTap: () {
                        // if (isWidgetsEnable == false) {
                        //   showCustomSnackBar(tr('otp_hold_time'), context,
                        //       isError: true);
                        //   return;
                        // }
                        if (_controller.text.isEmpty) {
                          showCustomSnackBar(tr('otp_validation'), context,
                              isError: true);
                          return;
                        }
                        setState(() {});
                        cubit.verifyOtp(
                            otp: _controller.text, phone: widget.phone);
                      },
                      title: tr('activate'),
                    ),
                    const SizedBox(height: 16),
                    BlocConsumer<AuthCubit, AuthStates>(
                      listener: (context, state) {
                        if (state is ResendOtpSuccessState) {
                          showCustomSnackBar(state.message, context,
                              isError: false);

                          _setTimer();
                          setState(() {});
                        } else if (state is ResendOtpErrorState) {
                          showCustomSnackBar(state.message, context,
                              isError: true);
                        }
                      },
                      builder: (context, state) {
                        if (state is ResendOtpLoadingState) {
                          return const AppProgressBar();
                        }
                        return InkWell(
                          onTap: _counter == 0
                              ? () => cubit.resendOtp(phone: widget.phone)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: _counter == 0
                                  ? Theme.of(context)
                                      .primaryColor
                                      .withValues(alpha: 0.5)
                                  : ColorsManager.scaffoldBackgroundColor,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _counter == 0
                                        ? Theme.of(context).primaryColor
                                        : ColorsManager.surface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    formattedTime.toString(),
                                    style: (_counter == 0
                                            ? Theme.of(context)
                                                .textTheme
                                                .displaySmall
                                            : Theme.of(context)
                                                .textTheme
                                                .bodyLarge)
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_DEFAULT,
                                            fontWeight: FontWeight.w400),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  tr('resend_otp'),
                                  style: (_counter == 0
                                          ? Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                          : Theme.of(context)
                                              .textTheme
                                              .bodyLarge)
                                      ?.copyWith(
                                          fontSize: Dimensions.FONT_SIZE_SMALL,
                                          fontWeight: FontWeight.w400),
                                ),
                                const SizedBox(width: 12),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
