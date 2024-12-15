import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class SimpleDropDown<T> extends StatefulWidget {
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  final String? labelText;
  final String? text;
  final List<T>? list;
  final FormFieldValidator<T>? validator;
  const SimpleDropDown({
    super.key,
    this.value,
    @required this.onChanged,
    this.hintText,
    this.labelText,
    this.text,
    @required this.list,
    @required this.validator,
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
        if (widget.labelText != null) ...{
          Text(
            widget.labelText!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
        },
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

          onSelected: widget.onChanged,
          keyboardType: TextInputType.none,
          hintText: widget.hintText,
          // labelText: widget.labelText,
          textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w400,
              fontSize: Dimensions.FONT_SIZE_LARGE),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                ),
            labelStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                ),
            contentPadding: const EdgeInsets.all(8),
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
      ],
    );
  }
}
