import 'dart:io';

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/auth/auth_states.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/form_widgets/simple_dropdown.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/models/general_model.dart';
import 'package:quiver/strings.dart';

class EditDataScreen extends StatefulWidget {
  const EditDataScreen({super.key});

  @override
  State<EditDataScreen> createState() => _EditDataScreenState();
}

class _EditDataScreenState extends State<EditDataScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _birthdateController =
      TextEditingController(text: '24-09-2023');
  bool _autoValidate = false;
  final TextEditingController _phoneController = TextEditingController();
  String? _name;
  GeneralModel? _gender;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    AuthCubit.get(context).updateProfile(
        phone: _phoneController.text,
        name: _name,
        gender: _gender?.id,
        birthDate: _birthdateController.text);
  }

  _initData() async {
    final GeneralCubit generalCubit = GeneralCubit.get(context);
    final AuthCubit cubit = AuthCubit.get(context);

    generalCubit.getGeneralData(endpoint: ApiNames.genders);
    await cubit.getProfile();

    _phoneController.text =
        cubit.currentUser?.phone?.replaceFirst('966', '') ?? '';
    _name = cubit.currentUser?.name ?? '';
    _birthdateController.text = cubit.currentUser?.birthDate ?? '';
    if (cubit.currentUser?.gender != null) {
      _gender = generalCubit.generalsData
          ?.firstWhereOrNull((data) => data.id == cubit.currentUser!.gender!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('edit_profile'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: BlocConsumer<AuthCubit, AuthStates>(
        listener: (context, state) {
          if (state is GetProfileErrorState) {
            showCustomSnackBar(state.error, context, isError: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
        },
        builder: (context, state) {
          if (state is GetProfileLoadingState) {
            return Center(
              child: AppProgressBar(),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.zero,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Form(
                        key: _formKey,
                        autovalidateMode: _autoValidate
                            ? AutovalidateMode.always
                            : AutovalidateMode.disabled,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 24),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10)),
                          ),
                          child: Column(
                            children: [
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
                                  } else if (PhoneChecker.isNotValid(
                                      phone ?? '')) {
                                    return tr('invalid_phone_validation');
                                  } else {
                                    return null;
                                  }
                                },
                                // validator: Validator(
                                //   rules: [
                                //     RequiredRule(
                                //         validationMessage:
                                //             tr('phone_validation')),
                                //   ],
                                // ).call,
                              ),
                              12.ph,
                              InputFormField(
                                above: true,
                                isShowRequired: true,
                                // readOnly: _isLoading,
                                labelText: tr('full_name'),
                                hintText: tr('enter_full_name'),
                                initialValue: _name,
                                suffixIcon: SvgPicture.asset('user'.toSvg),
                                onChanged: (name) {
                                  _name = name;
                                  setState(() {});
                                  return null;
                                },
                                validator: Validator(
                                  rules: [
                                    RequiredRule(
                                        validationMessage:
                                            tr('full_name_validation')),
                                    MinLengthRule(3,
                                        validationMessage: tr(
                                            'full_name_min_length_validation')),
                                    MaxLengthRule(50,
                                        validationMessage: tr(
                                            'full_name_max_length_validation')),
                                    RegexRule(r"^[a-zA-Z ا-ي]+$",
                                        validationMessage:
                                            tr('full_name_invalid')),
                                  ],
                                ).call,
                              ),
                              12.ph,
                              InputFormField(
                                above: true,
                                readOnly: true,
                                onTap: () async {
                                  final date = await showDatePicker(
                                      context: context,
                                      firstDate: DateTime(1960),
                                      lastDate:
                                          DateTime(DateTime.now().year - 10),
                                      initialDate:
                                          DateTime(DateTime.now().year - 10),
                                      initialEntryMode:
                                          DatePickerEntryMode.calendarOnly);

                                  if (date != null) {
                                    _birthdateController.text =
                                        DateFormat('dd-MM-y', 'en')
                                            .format(date);
                                    setState(() {});
                                  }
                                },
                                controller: _birthdateController,
                                labelText: tr('birthdate'),
                                hintText: tr('enter_birthdate'),
                                suffixIcon: SvgPicture.asset('calendar'.toSvg),
                                // validator: Validator(
                                //   rules: [
                                //     RequiredRule(
                                //         validationMessage:
                                //             tr('birthdate_validation')),
                                //   ],
                                // ).call,
                              ),
                              12.ph,
                              BlocConsumer<GeneralCubit, GeneralStates>(
                                  listener: (context, state) {
                                if (state is GetDataErrorState) {
                                  showCustomSnackBar(state.error, context,
                                      isError: true);
                                }
                              }, builder: (context, state) {
                                if (state is GetDataLoadingState ||
                                    state is GetProfileLoadingState) {
                                  return Center(
                                    child: Platform.isAndroid
                                        ? const CircularProgressIndicator()
                                        : const CupertinoActivityIndicator(),
                                  );
                                }
                                return SimpleDropDown<GeneralModel>(
                                  list:
                                      context.read<GeneralCubit>().generalsData,
                                  above: true,
                                  labelText: tr('gender'),
                                  hintText: tr('select_gender'),
                                  onChanged: (v) {},
                                  onSaved: (gender) => _gender = gender,
                                  value: _gender,
                                  validator: null,
                                  // validator: Validator(
                                  //   rules: [
                                  //     RequiredRule(
                                  //         validationMessage: tr('gender_validation')),
                                  //   ],
                                  // ).call,
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 20),
                        child: BlocConsumer<AuthCubit, AuthStates>(
                            listener: (context, state) {
                          if (state is UpdateProfileSuccessState) {
                            Navigator.pop(context);
                          } else if (state is UpdateProfileErrorState) {
                            showCustomSnackBar(state.error, context,
                                isError: true);
                          }
                        }, builder: (context, state) {
                          if (state is UpdateProfileLoadingState) {
                            return Center(
                              child: Platform.isAndroid
                                  ? const CircularProgressIndicator()
                                  : const CupertinoActivityIndicator(),
                            );
                          }
                          return CustomButton(
                            onTap: _submit,
                            title: tr('save'),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
