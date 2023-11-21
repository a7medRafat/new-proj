import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/form_widgets/simple_dropdown.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class EditDataScreen extends StatefulWidget {
  const EditDataScreen({Key? key}) : super(key: key);

  @override
  State<EditDataScreen> createState() => _EditDataScreenState();
}

class _EditDataScreenState extends State<EditDataScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _birthdateController =
      TextEditingController(text: '24-09-2023');
  bool _autoValidate = false;
  bool _isLoading = false;
  final TextEditingController _phoneController =
      TextEditingController(text: '594876332');
  // String? _phone = '594876332';
  String? _name;
  String? _gender = tr('male');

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
      Navigator.pop(context);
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
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('change_name_phone'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: LayoutBuilder(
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
                            controller: _phoneController,
                            readOnly: _isLoading,
                            labelText: tr('phone'),
                            initialValue: '594876332',
                            hintText: '543543543',
                            // isValidating: isBlank(_phone),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            onChanged: (phone) {
                              // _phone = phone;
                              setState(() {});
                            },
                            validator: Validator(
                              rules: [
                                RequiredRule(
                                    validationMessage: tr('phone_validation')),
                              ],
                            ),
                          ),
                          12.ph,
                          InputFormField(
                            above: true,
                            readOnly: _isLoading,
                            labelText: tr('full_name'),
                            hintText: tr('enter_full_name'),
                            initialValue: 'Ahmed Mohamed',
                            suffixIcon: SvgPicture.asset('user'.toSvg),
                            onChanged: (name) {
                              _name = name;
                              setState(() {});
                            },
                            // validator: Validator(
                            //   rules: [
                            //     RequiredRule(
                            //         validationMessage:
                            //             tr('full_name_validation')),
                            //   ],
                            // ),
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
                            // validator: Validator(
                            //   rules: [
                            //     RequiredRule(
                            //         validationMessage:
                            //             tr('birthdate_validation')),
                            //   ],
                            // ),
                          ),
                          12.ph,
                          SimpleDropDown<String>(
                            list: [tr('male'), tr('female')],
                            above: true,
                            labelText: tr('gender'),
                            hintText: tr('select_gender'),
                            value: _gender,
                            onChanged: (v) {},
                            onSaved: (gender) => _gender = gender,
                            // validator: Validator(
                            //   rules: [
                            //     RequiredRule(
                            //         validationMessage: tr('gender_validation')),
                            //   ],
                            // ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: [
                        20.ph,
                        !_isLoading
                            ? CustomButton(
                                onTap: _submit,
                                title: tr('save'),
                              )
                            : Center(
                                child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).primaryColor),
                              )),
                        8.ph,
                        CustomButton(
                          onTap: () => Navigator.pop(context),
                          title: tr('cancel'),
                          color: Theme.of(context).colorScheme.background,
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                        20.ph,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
