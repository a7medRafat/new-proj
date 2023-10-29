import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/auth/otp_screen.dart';
import 'package:jai/features/screens/auth/signup_screen.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/custom_packages/double_back_to_close/custom_double_back_to_close.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:quiver/strings.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _isLoading = false;
  bool _hasBiometricLogin = true;
  String? _phone;

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();
    try {
      _isLoading = true;
      setState(() {});
      // final fcmToken = await context.read<AppProvider>().getFCMToken();
      // if (!mounted) return;
      // await context.read<AuthProvider>().login(_phone!, _password!, fcmToken!);
      // if (!mounted) return;
      // _isLoading = false;
      // setState(() {});
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (_) => OTPScreen(phone: _phone ?? ''),
        ),
        // CustomRouterAnimation(OTPScreen(phone: _phone ?? '')),
      );
      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      setState(() {});
      // showCustomSnackBar(readableError(e), context, isError: true);
    }
  }

  _checkFingerprint() async {
    final LocalAuthentication auth = LocalAuthentication();

    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    final bool canAuthenticate =
        canAuthenticateWithBiometrics || await auth.isDeviceSupported();

    final List<BiometricType> availableBiometrics =
        await auth.getAvailableBiometrics();

    _hasBiometricLogin = canAuthenticate && availableBiometrics.isNotEmpty;
    setState(() {});
    // if (canAuthenticate && availableBiometrics.isNotEmpty) {
    //   // Some biometrics are enrolled.
    //   // print('000000 $canAuthenticateWithBiometrics');
    //   // print('111111 $canAuthenticate');
    //   // print('typeeee ${availableBiometrics}');
    //   // for (final type in availableBiometrics) {
    //   //   print('typeeee ${type.name}');
    //   // }
    //
    //
    //
    //   // print('dsa;djkaslj ${didAuthenticate}');
    // }
    // //
    // // if (availableBiometrics.contains(BiometricType.strong) ||
    // //     availableBiometrics.contains(BiometricType.face)) {
    // //   // Specific types of biometrics are available.
    // //   // Use checks like this with caution!
    // // }
  }

  @override
  void initState() {
    super.initState();
    _checkFingerprint();
  }

  _loginFingerPrint() async {
    try {
      final LocalAuthentication auth = LocalAuthentication();
      final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to show account balance',
          options: const AuthenticationOptions(
            // biometricOnly: true,
            // sensitiveTransaction: true,
            // stickyAuth: true,
            useErrorDialogs: false,
          ));

      if (didAuthenticate) {
        if (!mounted) return;
        // print('! didAuthenticate');
        Navigator.pushAndRemoveUntil(
            context,
            CupertinoPageRoute(
              builder: (_) => const NavScreen(),
            ),
            (route) => false);
      }
    } on PlatformException catch (e, s) {
      if (e.code == auth_error.notEnrolled) {
        // Add handling of no hardware here.
      } else if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        // ...
        print('sadkaljsdklajsdlksajdlk');
      } else {
        // ...
      }
      print(e);
      print(s);
      print(e.code);
      exit(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      body: CustomDoubleBackToClose(
        child: Form(
          key: _formKey,
          autovalidateMode: _autoValidate
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            reverse: true,
            padding: EdgeInsets.zero,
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
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                              text: tr('welcome'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                      fontWeight: FontWeight.w700)),
                          WidgetSpan(child: 4.pw),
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
                    28.ph,
                    InputFormField(
                      above: true,
                      isPhone: true,
                      readOnly: _isLoading,
                      labelText: tr('phone'),
                      hintText: '543543543',
                      isValidating: isBlank(_phone),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (phone) {
                        setState(() {
                          _phone = phone;
                        });
                      },
                      validator: Validator(
                        rules: [
                          RequiredRule(
                              validationMessage: tr('phone_validation')),
                        ],
                      ),
                    ),
                    16.ph,
                    !_isLoading
                        ? Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: CustomButton(
                                  onTap: _submit,
                                  title: tr('login'),
                                ),
                              ),
                              if (_hasBiometricLogin) ...{
                                10.pw,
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
                          )
                        : Center(
                            child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).primaryColor),
                          )),
                    60.ph,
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
                              WidgetSpan(child: 4.pw),
                              TextSpan(
                                  text: tr('create_account'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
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
                  ],
                ),
              ),
              50.ph,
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
