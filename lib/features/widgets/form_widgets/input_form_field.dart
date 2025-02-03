import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

import '../../../core/widgets/phoneCodeWidget.dart';

class InputFormField extends StatelessWidget {
  final FocusNode? focusNode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isSearch;
  final String? hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final bool? obscure;
  final bool? enabled;
  final bool isPhone;
  final bool hasConstraints;
  final String? Function(String?)? onSaved;
  final String? Function(String?)? onChanged;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final bool isShowRequired;
  final Color? borderColor;
  final Color? fillColor;
  final bool filled;
  final bool readOnly;
  final bool above;
  final BorderRadius borderRadius;
  final double? fontSize;
  final TextEditingController? controller;
  final Function()? onTap;
  final TextDirection? textDirection;

  const InputFormField({
    super.key,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.fontSize,
    this.isSearch = false,
    this.isShowRequired = false,
    this.isPhone = false,
    this.textDirection,
    this.labelText,
    this.onTap,
    this.readOnly = false,
    this.above = false,
    this.hasConstraints = true,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.fillColor,
    this.maxLength,
    this.obscure,
    this.enabled,
    this.onSaved,
    this.onChanged,
    this.filled = false,
    this.minLines,
    this.maxLines,
    this.autofillHints,
    this.textInputAction,
    this.borderColor,
    this.borderRadius = BorderRadius.zero,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (labelText != null && above) ...{
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                labelText!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
              ),
              if (isShowRequired)
                Text(
                  '*',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
            ],
          ),
        },
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                // textDirection: textDirection,
                onTap: onTap,
                controller: controller,

                enabled: enabled ?? true,
                obscureText: obscure ?? false,
                keyboardType: keyboardType,
                maxLength: maxLength,
                autofillHints: autofillHints,
                textAlign: TextAlign.start,
                inputFormatters: inputFormatters,
                textInputAction: textInputAction,
                validator: validator,
                onSaved: onSaved,
                onChanged: onChanged,
                minLines: minLines,
                maxLines: maxLines ?? 1,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: fontSize ?? Dimensions.FONT_SIZE_LARGE,
                    ),
                cursorColor: Theme.of(context).primaryColor,
                readOnly: readOnly,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: fillColor ?? ColorsManager.scaffoldBackgroundColor,
                  hintText: hintText,
                  labelText: above ? null : labelText,
                  hintStyle: isSearch
                      ? Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: Dimensions.FONT_SIZE_SMALL)
                      : null,
                  prefixIcon: prefixIcon == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: hasConstraints ? 8.0 : 0.0),
                          child: prefixIcon,
                        ),
                  disabledBorder: borderColor == null
                      ? null
                      : OutlineInputBorder(
                          borderSide: borderColor == null
                              ? BorderSide.none
                              : BorderSide(color: borderColor!),
                          borderRadius: borderRadius,
                        ),
                  enabledBorder: borderColor == null
                      ? null
                      : OutlineInputBorder(
                          borderSide: borderColor == null
                              ? BorderSide.none
                              : BorderSide(color: borderColor!),
                          borderRadius: borderRadius,
                        ),
                  focusedBorder: borderColor == null
                      ? null
                      : OutlineInputBorder(
                          borderSide: borderColor == null
                              ? BorderSide.none
                              : BorderSide(color: borderColor!),
                          borderRadius: borderRadius,
                        ),
                  border: borderColor == null
                      ? null
                      : OutlineInputBorder(
                          borderSide: borderColor == null
                              ? BorderSide.none
                              : BorderSide(color: borderColor!),
                          borderRadius: borderRadius,
                        ),
                  prefixIconConstraints:
                      const BoxConstraints(maxWidth: 60, maxHeight: 60),
                  // prefixIconConstraints: hasConstraints
                  //     ? const BoxConstraints(maxWidth: 60, maxHeight: 60)
                  //     : null,
                  suffixIcon: suffixIcon == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.all(isSearch ? 2 : 12),
                          child: suffixIcon,
                        ),
                  counterText: "",
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
            if (isPhone) ...{
              const SizedBox(width: 8),
              PhoneCodeWidget(
                fillColor: fillColor,
                fontSize: fontSize,
              )
            },
          ],
        ),
      ],
    );
  }
}
