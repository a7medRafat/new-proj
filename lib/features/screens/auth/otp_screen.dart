import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:pin_code_text_field/pin_code_text_field.dart';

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
  String? _smsCode;
  int _counter = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _setTimer();
  }

  _setTimer() {
    _timer?.cancel();
    _counter = 60;
    if (mounted) setState(() {});

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_counter > 0) _counter--;
      if (mounted) setState(() {});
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
            25.ph,
            Text(
              tr('otp'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                  fontWeight: FontWeight.w700),
            ),
            11.ph,
            Text(
              tr(
                'otp_desc',
                namedArgs: {'phone': widget.phone},
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w400),
            ),
            28.ph,
            Center(
              child: PinCodeTextField(
                autofocus: true,
                controller: _controller,
                defaultBorderColor: Colors.transparent,
                hasTextBorderColor: Theme.of(context).colorScheme.secondary,
                maxLength: pinLength,
                hasError: hasError,
                pinBoxColor: Theme.of(context).scaffoldBackgroundColor,
                pinBoxRadius: 8,
                pinBoxBorderWidth: 1,
                onTextChanged: (text) {
                  setState(() {
                    hasError = false;
                  });
                  _smsCode = text;
                },
                onDone: (text) {},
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
            16.ph,
            CustomButton(
              onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => const NavScreen(),
                  ),
                  (route) => false),
              title: tr('activate'),
            ),
            16.ph,
            InkWell(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: _counter == 0
                      ? Theme.of(context).primaryColor.withOpacity(0.5)
                      : Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _counter == 0
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).colorScheme.background,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _counter.toString(),
                        style: (_counter == 0
                                ? Theme.of(context).textTheme.displaySmall
                                : Theme.of(context).textTheme.bodyLarge)
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w400),
                      ),
                    ),
                    5.pw,
                    Text(
                      tr('resend_otp'),
                      style: (_counter == 0
                              ? Theme.of(context).textTheme.displaySmall
                              : Theme.of(context).textTheme.bodyLarge)
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.w400),
                    ),
                    12.pw,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
