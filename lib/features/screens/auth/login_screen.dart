import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/auth/auth_states.dart';
import 'package:jai/features/screens/auth/contact_us_screen.dart';
import 'package:jai/features/screens/auth/otp_screen.dart';
import 'package:jai/features/screens/auth/signup_screen.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/models/user_model.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:quiver/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _hasBiometricLogin = true;
  bool _isGuest = false;
  final TextEditingController _phoneController = TextEditingController();

  SharedPreferences? _preferences;
  DateTime? savedTime;
  @override
  void initState() {
    super.initState();
    _checkData();
  }

  Future<int?> _getHoldTime() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    int? holdTime = preferences.getInt(AppConstants.Hold_TIME_KEY);
    return holdTime;
  }

  Future<String?> _getHoldNumber() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? holdNumber = preferences.getString(AppConstants.Hold_NUMBER_KEY);
    return holdNumber;
  }

  Future<DateTime?> _loadSavedTime() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    int savedTimestamp =
        preferences.getInt(AppConstants.OTP_SAVED_TIMER_KEY) ?? 0;
    savedTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
    return savedTime;
  }

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }
    _loadSavedTime();
    int? holdTime = await _getHoldTime();
    String? holdNumber = await _getHoldNumber();

    bool isTimeExceeded =
        Utils.isTimeExceeded(savedTime: savedTime, holdTime: holdTime);
    if (!isTimeExceeded && holdNumber.toString() == _phoneController.text) {
      int holdTimeInSeconds = (holdTime ?? 3) * 60;

      int elapsedTime = DateTime.now().difference(savedTime!).inSeconds;
      int remainingTime = holdTimeInSeconds - elapsedTime;

      int minutes = (remainingTime ~/ 60);
      int seconds = (remainingTime % 60);
      var remaining =
          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

      showCustomSnackBar(
          tr('too_many_attempts_with_time', namedArgs: {'time': remaining}),
          context,
          isError: true);
      return;
    }
    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    final AuthCubit cubit = AuthCubit.get(context);

    cubit.login(phone: _phoneController.text, isRegistration: false);
  }

  Future<void> _checkFingerprint() async {
    final LocalAuthentication auth = LocalAuthentication();

    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    final bool canAuthenticate =
        canAuthenticateWithBiometrics || await auth.isDeviceSupported();

    final List<BiometricType> availableBiometrics =
        await auth.getAvailableBiometrics();

    _hasBiometricLogin = canAuthenticate && availableBiometrics.isNotEmpty;
    setState(() {});
  }

  _loginFingerPrint() async {
    try {
      final AuthCubit cubit = AuthCubit.get(context);

      final LocalAuthentication auth = LocalAuthentication();
      final bool didAuthenticate = await auth.authenticate(
          localizedReason: tr('fingerprint_login'),
          options: const AuthenticationOptions(
            // biometricOnly: true,
            // sensitiveTransaction: true,
            // stickyAuth: true,
            useErrorDialogs: false,
          ));

      if (didAuthenticate) {
        cubit.getProfile();
      }
    } on PlatformException catch (e) {
      if (e.code == auth_error.notEnrolled) {
        // Add handling of no hardware here.
      } else if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        // ...
      } else {}
    }
  }

  Future<void> _initialSharedpreferences() async {
    _preferences = await SharedPreferences.getInstance();
    _isGuest = _preferences?.getBool(AppConstants.IS_GUEST_KEY) ?? false;
    setState(() {});
  }

  _checkData() async {
    await Future.wait({
      _checkFingerprint(),
      _initialSharedpreferences(),
    });

    if (_hasBiometricLogin &&
        isNotBlank(_preferences?.getString(AppConstants.TOKEN))) {
      _loginFingerPrint();
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        body: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            reverse: true,
            padding: const EdgeInsets.only(),
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text.rich(TextSpan(
                      children: [
                        TextSpan(
                            text: tr('hello'),
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize:
                                        Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                    fontWeight: FontWeight.w700)),
                        WidgetSpan(child: const SizedBox(width: 4)),
                        TextSpan(
                            text: 'ツ',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize:
                                        Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                    fontWeight: FontWeight.w400)),
                      ],
                    )),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          // TextSpan(
                          //     text: tr('welcome'),
                          //     style: Theme.of(context)
                          //         .textTheme
                          //         .bodyLarge
                          //         ?.copyWith(
                          //             fontSize:
                          //                 Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                          //             fontWeight: FontWeight.w700)),
                          // WidgetSpan(child: const SizedBox(width: 4)),
                          TextSpan(
                              text: tr('sign_continue'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                      fontWeight: FontWeight.w400)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: InputFormField(
                        above: true,
                        isPhone: true,
                        isShowRequired: true,
                        controller: _phoneController,
                        // readOnly: _isLoading,
                        labelText: tr('phone'),
                        hintText: '543543543',
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9)
                        ],
                        validator: (phone) {
                          if (isBlank(phone)) {
                            return tr('phone_validation');
                          } else if (PhoneChecker.isNotValid(phone ?? '')) {
                            return tr('invalid_phone_validation');
                          } else {
                            return null;
                          }
                        },
                        // validator: Validator(
                        //   rules: [
                        //     RequiredRule(
                        //         validationMessage: tr('phone_validation')),
                        //   ],
                        // ).call,
                      ),
                    ),
                    const SizedBox(height: 16),
                    BlocConsumer<AuthCubit, AuthStates>(
                      listener: (context, state) {
                        if (state is LoginSuccessState) {
                          SharedPreferences.getInstance().then(
                            (prefs) =>
                                prefs.setBool(AppConstants.IS_GUEST_KEY, false),
                          );

                          showCustomSnackBar(state.message, context,
                              isError: false);
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) =>
                                  OTPScreen(phone: _phoneController.text),
                            ),
                          );
                        } else if (state is GetProfileSuccessState) {
                          Navigator.pushAndRemoveUntil(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => const NavScreen(),
                              ),
                              (route) => false);
                        } else if (state is GetProfileErrorState) {
                          showCustomSnackBar(state.message, context,
                              isError: true);
                        } else if (state is LoginErrorState) {
                          showCustomSnackBar(state.message, context,
                              isError: true);
                        }
                      },
                      builder: (context, state) {
                        if (state is LoginLoadingState ||
                            state is GetProfileLoadingState) {
                          return const AppProgressBar();
                        }
                        return Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomButton(
                                onTap: _submit,
                                title: tr('login'),
                              ),
                            ),
                            if (_hasBiometricLogin &&
                                isNotBlank(_preferences
                                    ?.getString(AppConstants.TOKEN))) ...{
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 1,
                                child: InkWell(
                                  onTap: _loginFingerPrint,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical:
                                            Dimensions.PADDING_SIZE_SMALL),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    alignment: Alignment.center,
                                    child:
                                        SvgPicture.asset('fingerprint'.toSvg),
                                  ),
                                ),
                              ),
                            },
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          final AuthCubit cubit = AuthCubit.get(context);
                          cubit.loginGuestFlow();
                        },
                        child: Text(
                          tr('login_as_guest'),
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  color: ColorsManager.primaryTeal,
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  fontWeight: FontWeight.w400,
                                  decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          CupertinoPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => const SignupScreen(),
                          ),
                        ),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                  text: tr('no_account'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w400)),
                              WidgetSpan(child: const SizedBox(width: 4)),
                              TextSpan(
                                  text: tr('create_account'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          color: ColorsManager.primaryTeal,
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w400,
                                          decoration:
                                              TextDecoration.underline)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Center(
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                              fullscreenDialog: true,
                              builder: (_) => const ContactUsScreen(),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 8,
                            children: [
                              Text(tr('have_problem'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w400)),
                              SvgPicture.asset(
                                'contact_us'.toSvg,
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    // TextSpan(
                                    //     text: tr('have_problem'),
                                    //     style: Theme.of(context)
                                    //         .textTheme
                                    //         .bodyLarge
                                    //         ?.copyWith(
                                    //             fontSize:
                                    //                 Dimensions.FONT_SIZE_DEFAULT,
                                    //             fontWeight: FontWeight.w400)),
                                    // WidgetSpan(child: const SizedBox(width: 4)),
                                    TextSpan(
                                        text: tr('contact_us'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                                fontSize:
                                                    Dimensions.FONT_SIZE_DEFAULT,
                                                fontWeight: FontWeight.w400,
                                                decoration:
                                                    TextDecoration.underline)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              Center(
                child: SvgPicture.asset(
                  'logo'.toSvg,
                  height: 100,
                  width: 65,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
