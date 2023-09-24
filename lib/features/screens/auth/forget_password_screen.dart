import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/pop_ups/password_sent_popup.dart';
import 'package:quiver/strings.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _isLoading = false;
  String? _email;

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
      // Navigator.push(
      //   context,
      //   CupertinoPageRoute(
      //     builder: (_) => OTPScreen(email: _email!),
      //   ),
      // );
      showDialog(
        context: context,
        builder: (_) => const PasswordSentPopUp(),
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
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('forget_password').replaceAll('?', '').replaceAll('؟', ''),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode:
            _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.PADDING_SIZE_DEFAULT,
              vertical: Dimensions.PADDING_SIZE_DEFAULT),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputFormField(
                above: true,
                readOnly: _isLoading,
                labelText: tr('email'),
                hintText: 'example@jai.com',
                keyboardType: TextInputType.emailAddress,
                onSaved: (email) => _email = email,
                suffixIcon: SvgPicture.asset('email'.toSvg),
                validator: (email) {
                  if (isBlank(email)) {
                    return tr('email_validation');
                  }
                  if (EmailChecker.isNotValid(email!)) {
                    return tr('email_invalid');
                  }
                  return null;
                },
              ),
              12.ph,
              !_isLoading
                  ? CustomButton(
                      onTap: _submit,
                      title: tr('send_password'),
                    )
                  : Center(
                      child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor),
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
