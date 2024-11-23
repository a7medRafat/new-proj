import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class InputFormField extends StatelessWidget {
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
  final BorderRadius? borderRadius;
  final double? height;
  final double? fontSize;
  final TextEditingController? controller;
  final Function()? onTap;
  final TextDirection? textDirection;

  const InputFormField({
    super.key,
    this.prefixIcon,
    this.suffixIcon,
    this.fontSize,
    this.isSearch = false,
    this.isShowRequired = false,
    this.isPhone = false,
    this.textDirection,
    this.labelText,
    this.onTap,
    this.height,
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
    this.borderRadius,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && above) ...{
          Row(
            children: [
              Text(
                labelText!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
              ),
              if (isShowRequired)
                Row(
                  children: [
                    2.pw,
                    Text(
                      '*',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
            ],
          ),
          4.ph,
        },
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPhone) ...{
              Container(
                height: height,
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: fillColor ?? Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(
                      8), // Optional: Adjust for your design
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  textDirection: Directionality.of(
                      context), // Dynamically respects RTL/LTR
                  children: [
                    if (Directionality.of(context) == TextDirection.rtl) ...[
                      Text(
                        '+966',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: fontSize ?? Dimensions.FONT_SIZE_LARGE,
                            ),
                      ),
                      4.pw,
                      SvgPicture.asset(
                        'arabic'.toSvg,
                        height: 13,
                        width: 13,
                        fit: BoxFit.scaleDown,
                      ),
                    ] else ...[
                      SvgPicture.asset(
                        'arabic'.toSvg,
                        height: 13,
                        width: 13,
                        fit: BoxFit.scaleDown,
                      ),
                      4.pw,
                      Text(
                        '+966',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: fontSize ?? Dimensions.FONT_SIZE_LARGE,
                            ),
                      ),
                    ]
                  ],
                ),
              ),
              8.pw,
            },
            Expanded(
              flex: 3,
              child: SizedBox(
                height: height,
                child: TextFormField(
                  textDirection: textDirection,
                  onTap: onTap,
                  controller: controller,
                  enabled: enabled ?? true,
                  obscureText: obscure ?? false,
                  keyboardType: keyboardType,
                  maxLength: maxLength,
                  autofillHints: autofillHints,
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
                    fillColor:
                        fillColor ?? Theme.of(context).scaffoldBackgroundColor,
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
                    disabledBorder: borderRadius == null && borderColor == null
                        ? null
                        : OutlineInputBorder(
                            borderSide: borderColor == null
                                ? BorderSide.none
                                : BorderSide(color: borderColor!),
                            borderRadius: borderRadius!,
                          ),
                    enabledBorder: borderRadius == null && borderColor == null
                        ? null
                        : OutlineInputBorder(
                            borderSide: borderColor == null
                                ? BorderSide.none
                                : BorderSide(color: borderColor!),
                            borderRadius: borderRadius!,
                          ),
                    focusedBorder: borderRadius == null && borderColor == null
                        ? null
                        : OutlineInputBorder(
                            borderSide: borderColor == null
                                ? BorderSide.none
                                : BorderSide(color: borderColor!),
                            borderRadius: borderRadius!,
                          ),
                    border: borderRadius == null && borderColor == null
                        ? null
                        : OutlineInputBorder(
                            borderSide: borderColor == null
                                ? BorderSide.none
                                : BorderSide(color: borderColor!),
                            borderRadius: borderRadius!,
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
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
