import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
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
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/features/screens/auth/otp_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/form_widgets/simple_dropdown.dart';
import 'package:jai/models/general_model.dart';
import 'package:quiver/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../cubit/general/general_states.dart';
import '../more/terms_conditions/terms_conditions_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _autoValidate = false;
  final TextEditingController _phoneController = TextEditingController();
  bool _isTermsChecked = false; // Terms And Condition Checkbox state
  bool _checkboxError = false; // Terms And Condition Checkbox validation error
  GeneralModel? _gender;
  bool _genderNotSet = false;
  DateTime? savedTime;

  Future<int?> _getHoldTime() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    int? holdTime = preferences.getInt(AppConstants.Hold_TIME_KEY);
    return holdTime;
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
      if (_gender == null) {
        setState(() => _genderNotSet = true);
      }
      return;
    }
    if (!_isTermsChecked) {
      showCustomSnackBar(tr('terms_conation_validation'), context,
          isError: true);
      setState(() {
        _checkboxError = true; // Show checkbox error
      });
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    _loadSavedTime();
    int? holdTime = await _getHoldTime();

    bool isTimeExceeded =
        Utils.isTimeExceeded(savedTime: savedTime, holdTime: holdTime);
    if (!isTimeExceeded) {
      // var remainingTime = DateTime.now().difference(savedTime!).inSeconds;
      int holdTimeInSeconds =
          (holdTime ?? 3) * 60; // Convert to seconds (default 3 min)

      int elapsedTime = DateTime.now().difference(savedTime!).inSeconds;
      int remainingTime =
          holdTimeInSeconds - elapsedTime; // Correct descending logic

      // var timer = remainingTime > 0 ? remainingTime : (holdTime! * 60);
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

    final AuthCubit cubit = AuthCubit.get(context);

    cubit.signup(
        phone: _phoneController.text,
        isRegistration: true,
        name: _nameController.text,
        lang: context.locale.languageCode,
        gender: _gender?.id,
        birthDate: _birthdateController.text);
  }

  @override
  void initState() {
    super.initState();

    GeneralCubit.get(context).getGeneralData(endpoint: ApiNames.genders);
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
          padding: const EdgeInsets.only(),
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
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr('enter_data'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 22),
                  InputFormField(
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
                    //     RequiredRule(validationMessage: tr('phone_validation')),
                    //   ],
                    // ).call,
                  ),
                  const SizedBox(height: 12),
                  InputFormField(
                    above: true,
                    isShowRequired: true,
                    // readOnly: _isLoading,
                    labelText: tr('full_name'),
                    hintText: tr('enter_full_name'),
                    controller: _nameController,
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('full_name_validation')),
                        MinLengthRule(3,
                            validationMessage:
                                tr('full_name_min_length_validation')),
                        MaxLengthRule(50,
                            validationMessage:
                                tr('full_name_max_length_validation')),
                        RegexRule(r"^[a-zA-Z ا-يأإآؤءى]+$",
                            validationMessage: tr('full_name_invalid')),
                      ],
                    ).call,
                  ),
                  const SizedBox(height: 12),
                  InputFormField(
                    above: true,
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        firstDate: DateTime(1960),
                        lastDate: DateTime(DateTime.now().year - 10),
                        initialDate: DateTime(DateTime.now().year - 10),
                        initialEntryMode: DatePickerEntryMode.calendarOnly,
                      );

                      if (date != null) {
                        _birthdateController.text =
                            DateFormat('y-MM-dd', 'en').format(date);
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
                    ).call,
                  ),
                  const SizedBox(height: 12),
                  BlocConsumer<GeneralCubit, GeneralStates>(
                    listener: (context, state) {
                      if (state is GetDataErrorState) {
                        showCustomSnackBar(state.message, context,
                            isError: true);
                      }
                    },
                    builder: (context, state) {
                      if (state is GetDataLoadingState) {
                        return const AppProgressBar();
                      }
                      return SimpleDropDown<GeneralModel>(
                          list: context.read<GeneralCubit>().generalsData,
                          labelText: tr('gender'),
                          hintText: tr('select_gender'),
                          onChanged: (gender) {
                            setState(() => _genderNotSet = false);
                            _gender = gender;
                          }
                          //  validator: null,
                          );
                    },
                  ),
                  if (_genderNotSet) ...{
                    const SizedBox(height: 8),
                    Text(
                      tr('gender_validation'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w700),
                    ),
                  },
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Checkbox(
                        value: _isTermsChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            _isTermsChecked = value ?? false;
                            _checkboxError = false;
                          });
                        },
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const TermsConditionsScreen(),
                            )),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                  text: tr('i_agree'),
                                  style: _checkboxError
                                      ? Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_LARGE,
                                              fontWeight: FontWeight.w600)
                                      : Theme.of(context).textTheme.bodyLarge),
                              WidgetSpan(child: const SizedBox(width: 4)),
                              TextSpan(
                                  text: tr('terms_conditions'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w400,
                                          color: ColorsManager.primaryColor,
                                          decoration:
                                              TextDecoration.underline)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  BlocConsumer<AuthCubit, AuthStates>(
                    listener: (context, state) {
                      if (state is RegisterSuccessState) {
                        showCustomSnackBar(state.message, context,
                            isError: false);
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) =>
                                OTPScreen(phone: _phoneController.text),
                          ),
                        );
                      } else if (state is RegisterErrorState) {
                        showCustomSnackBar(state.message, context,
                            isError: true);
                      }
                    },
                    builder: (context, state) {
                      if (state is RegisterLoadingState) {
                        return const AppProgressBar();
                      }
                      return CustomButton(
                        onTap: _submit,
                        title: tr('signup'),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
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
                            WidgetSpan(child: const SizedBox(width: 4)),
                            TextSpan(
                                text: tr('login_now'),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        fontWeight: FontWeight.w400,
                                        color: ColorsManager.primaryTeal,
                                        decoration: TextDecoration.underline)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
