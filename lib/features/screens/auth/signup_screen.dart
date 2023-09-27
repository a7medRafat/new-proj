import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/auth/otp_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/form_widgets/simple_dropdown.dart';
import 'package:quiver/strings.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _birthdateController = TextEditingController();
  bool _autoValidate = false;
  bool _isLoading = false;
  String? _phone;
  String? _name;
  String? _gender;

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
      );
      _isLoading = false;
      setState(() {});
    } catch (e) {
      _isLoading = false;
      setState(() {});
      // showCustomSnackBar(readableError(e), context, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      body: Form(
        key: _formKey,
        autovalidateMode:
            _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          reverse: true,
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                            text: tr('dear_user'),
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
                  10.ph,
                  Text(
                    tr('enter_data'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                  22.ph,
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
                      _phone = phone;
                      setState(() {});
                    },
                    validator: Validator(
                      rules: [
                        RequiredRule(validationMessage: tr('phone_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  InputFormField(
                    above: true,
                    readOnly: _isLoading,
                    labelText: tr('full_name'),
                    hintText: tr('enter_full_name'),
                    suffixIcon: SvgPicture.asset('user'.toSvg),
                    onChanged: (name) {
                      _name = name;
                      setState(() {});
                    },
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('full_name_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  InputFormField(
                    above: true,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        firstDate: DateTime(1960),
                        lastDate: DateTime(DateTime.now().year - 10),
                        initialDate: DateTime(DateTime.now().year - 10),
                      );

                      if (date != null) {
                        _birthdateController.text =
                            DateFormat('dd-MM-y').format(date);
                        setState(() {});
                      }
                    },
                    controller: _birthdateController,
                    labelText: tr('birthdate'),
                    hintText: tr('enter_birthdate'),
                    suffixIcon: SvgPicture.asset('calendar'.toSvg),
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('birthdate_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  SimpleDropDown<String>(
                    list: [tr('male'), tr('female')],
                    above: true,
                    labelText: tr('gender'),
                    hintText: tr('select_gender'),
                    onChanged: (v) {},
                    onSaved: (gender) => _gender = gender,
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('gender_validation')),
                      ],
                    ),
                  ),
                  16.ph,
                  !_isLoading
                      ? CustomButton(
                          onTap: _submit,
                          title: tr('signup'),
                        )
                      : Center(
                          child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor),
                        )),
                  20.ph,
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                                text: tr('have_account'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        fontWeight: FontWeight.w400)),
                            WidgetSpan(child: 4.pw),
                            TextSpan(
                                text: tr('login_now'),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        fontWeight: FontWeight.w400,
                                        decoration: TextDecoration.underline)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            20.ph,
            Center(
              child: SvgPicture.asset(
                'logo'.toSvg,
                height: 50,
                width: 35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
