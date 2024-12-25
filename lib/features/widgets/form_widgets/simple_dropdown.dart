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
  const SimpleDropDown({
    super.key,
    this.value,
    @required this.onChanged,
    this.isShowRequired = false,
    this.hintText,
    this.labelText,
    this.text,
    @required this.list,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                widget.labelText!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
              ),
              if (widget.isShowRequired)
                Row(
                  children: [
                    const SizedBox(width: 2),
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
          menuHeight: 200,
          onSelected: widget.onChanged,
          keyboardType: TextInputType.none,
          hintText: widget.hintText,
          // labelText: widget.labelText,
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
