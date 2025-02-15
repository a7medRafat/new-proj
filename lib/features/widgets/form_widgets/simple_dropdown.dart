import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class SimpleDropDown<T> extends StatefulWidget {
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  final String? labelText;
  final bool isShowRequired;
  final String? text;
  final List<T>? list;
  final FormFieldValidator<T>? validator;

  const SimpleDropDown({
    super.key,
    this.value,
    @required this.onChanged,
    this.isShowRequired = false,
    this.hintText,
    this.labelText,
    this.text,
    @required this.list,
    this.validator,
  });

  @override
  State<SimpleDropDown> createState() => _SimpleDropDownState<T>();
}

class _SimpleDropDownState<T> extends State<SimpleDropDown<T>> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null)
          Row(
            spacing: 4,
            children: [
              Text(
                widget.labelText!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
              ),
              if (widget.isShowRequired)
                Text(
                  '*',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
            ],
          ),
        FormField<T>(
          validator: widget.validator,
          builder: (FormFieldState<T> field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownMenu<T>(
                  dropdownMenuEntries: widget.list
                          ?.map(
                            (item) => DropdownMenuEntry<T>(
                              value: item,
                              label: item.toString(),
                            ),
                          )
                          .toList() ??
                      [],
                  enableSearch: false,
                  width: double.infinity,
                  initialSelection: widget.value,
                  menuHeight: 200,
                  onSelected: (selectedValue) {
                    field.didChange(selectedValue);
                    widget.onChanged?.call(selectedValue);
                  },
                  keyboardType: TextInputType.none,
                  hintText: widget.hintText,
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: Dimensions.FONT_SIZE_DEFAULT),
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    fillColor: ColorsManager.scaffoldBackgroundColor,
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        ),
                    labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  trailingIcon: SvgPicture.asset(
                    'arrow_down'.toSvg,
                    colorFilter: ColorFilter.mode(
                        (widget.list?.isNotEmpty ?? false)
                            ? Theme.of(context).primaryColor
                            : Colors.grey,
                        BlendMode.srcIn),
                  ),
                ),
                if (field.errorText != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                        top: 8.0, start: 8.0, end: 8.0),
                    child: Text(
                      field.errorText ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
