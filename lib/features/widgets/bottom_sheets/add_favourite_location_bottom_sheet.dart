import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class AddFavouriteLocationBottomSheet extends StatefulWidget {
  const AddFavouriteLocationBottomSheet({Key? key, required this.name})
      : super(key: key);

  final String name;

  @override
  State<AddFavouriteLocationBottomSheet> createState() =>
      _AddFavouriteLocationBottomSheetState();
}

class _AddFavouriteLocationBottomSheetState
    extends State<AddFavouriteLocationBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _isLoading = false;
  String? _locationName;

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
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Form(
        key: _formKey,
        autovalidateMode:
            _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            color: Theme.of(context).cardColor,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          SvgPicture.asset('location_circle'.toSvg),
                          12.pw,
                          Expanded(
                            child: Text(
                              widget.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                      fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          10.pw,
                        ],
                      ),
                    ),
                  ),
                  const Close(),
                ],
              ),
              4.ph,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InputFormField(
                      above: true,
                      readOnly: _isLoading,
                      labelText: tr('name'),
                      hintText: tr('enter_location_name'),
                      onSaved: (locationName) => _locationName = locationName,
                      validator: Validator(
                        rules: [
                          RequiredRule(
                              validationMessage:
                                  tr('location_name_validation')),
                        ],
                      ),
                    ),
                    12.ph,
                    Column(
                      children: [
                        20.ph,
                        !_isLoading
                            ? CustomButton(
                                onTap: _submit,
                                title: tr('confirm'),
                              )
                            : Center(
                                child: Platform.isAndroid
                                    ? const CircularProgressIndicator()
                                    : const CupertinoActivityIndicator(),
                              ),
                        20.ph,
                      ],
                    ),
                  ],
                ),
              ),
              38.ph,
              MediaQuery.of(context).viewInsets.bottom.ph,
            ],
          ),
        ),
      ),
    );
  }
}
