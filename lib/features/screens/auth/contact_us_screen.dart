import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/auth/auth_states.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:quiver/strings.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  final TextEditingController _phoneController = TextEditingController();
  String? _name;
  String? _subject;
  String? _problem;

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    final AuthCubit cubit = AuthCubit.get(context);

    cubit.contactUs(
        phone: _phoneController.text,
        name: _name ?? '',
        problem: _problem ?? '',
        subject: _subject ?? '');
  }

  @override
  void initState() {
    super.initState();
    final GeneralCubit cubit = GeneralCubit.get(context);

    cubit.getGeneralData(endpoint: ApiNames.genders);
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
                            text: tr('welcome'),
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize:
                                        Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                    fontWeight: FontWeight.w700)),
                        WidgetSpan(child: const SizedBox(width: 4)),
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
                  const SizedBox(height: 10),
                  Text(
                    tr('add_problem'),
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
                    onChanged: (phone) {
                      setState(() {});
                      return null;
                    },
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
                    suffixIcon: SvgPicture.asset('user'.toSvg),
                    onChanged: (name) {
                      _name = name;
                      setState(() {});
                      return null;
                    },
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
                        RegexRule(r"^[a-zA-Z ا-ي]+$",
                            validationMessage: tr('full_name_invalid')),
                      ],
                    ).call,
                  ),
                  const SizedBox(height: 12),
                  InputFormField(
                    above: true,
                    isShowRequired: true,
                    // readOnly: _isLoading,
                    labelText: tr('subject'),
                    hintText: tr('enter_subject'),
                    suffixIcon: const Icon(Icons.subject),
                    onChanged: (subject) {
                      _subject = subject;
                      setState(() {});
                      return null;
                    },
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('subject_validation')),
                        MinLengthRule(3,
                            validationMessage:
                                tr('subject_min_length_validation')),
                        MaxLengthRule(50,
                            validationMessage:
                                tr('subject_max_length_validation')),
                        RegexRule(r"^[a-zA-Z0-9 ا-ي]+$",
                            validationMessage: tr('subject_invalid')),
                      ],
                    ).call,
                  ),
                  const SizedBox(height: 12),
                  InputFormField(
                    above: true,
                    isShowRequired: true,
                    // readOnly: _isLoading,
                    labelText: tr('problem'),
                    hintText: tr('enter_your_problem'),
                    maxLines: 3,
                    onChanged: (problem) {
                      _problem = problem;
                      setState(() {});
                      return null;
                    },
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('problem_validation')),
                        MinLengthRule(20,
                            validationMessage:
                                tr('problem_min_length_validation')),
                      ],
                    ).call,
                  ),
                  const SizedBox(height: 16),
                  BlocConsumer<AuthCubit, AuthStates>(
                    listener: (context, state) {
                      if (state is ContactUsSuccessState) {
                        showCustomSnackBar(state.message, context,
                            isError: false);
                        Navigator.pop(context);
                      } else if (state is ContactUsErrorState) {
                        showCustomSnackBar(state.message, context,
                            isError: true);
                      }
                    },
                    builder: (context, state) {
                      if (state is ContactUsLoadingState) {
                        return const AppProgressBar();
                      }
                      return CustomButton(
                        onTap: _submit,
                        title: tr('submit'),
                      );
                    },
                  ),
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
