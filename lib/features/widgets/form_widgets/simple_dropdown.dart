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
  final bool small;
  final List<T>? list;
  final FormFieldValidator<T>? validator;
  final FormFieldSetter<T>? onSaved;
  final Widget? prefixIcon;
  final bool above;
  const SimpleDropDown({
    super.key,
    this.value,
    @required this.onChanged,
    this.hintText,
    this.small = false,
    this.above = false,
    this.labelText,
    this.text,
    @required this.list,
    @required this.validator,
    @required this.onSaved,
    this.prefixIcon,
  });

  @override
  State<SimpleDropDown> createState() => _SimpleDropDownState<T>();
}

class _SimpleDropDownState<T> extends State<SimpleDropDown<T>> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null && widget.above) ...{
          Text(
            widget.labelText!,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
        },
        DropdownButtonFormField<T>(
          dropdownColor: Theme.of(context).cardColor,
          value: widget.value,
          onChanged: widget.onChanged,
          focusNode: _focus,
          validator: widget.validator,
          onSaved: widget.onSaved,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w400,
              fontSize: Dimensions.FONT_SIZE_LARGE),
          icon: (widget.list?.isNotEmpty ?? false)
              ? SvgPicture.asset(
                  'arrow_down'.toSvg,
                  color: Theme.of(context).primaryColor,
                )
              : SvgPicture.asset(
                  'arrow_down'.toSvg,
                  color: Colors.grey,
                ),
          selectedItemBuilder: (context) =>
              widget.list
                  ?.map(
                    (e) => widget.small
                        ? SizedBox(
                            width: MediaQuery.sizeOf(context).width * 0.22,
                            child: Text(
                              '$e',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      fontSize: Dimensions.FONT_SIZE_LARGE),
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        : Text(
                            '$e',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    fontSize: Dimensions.FONT_SIZE_LARGE),
                            overflow: TextOverflow.ellipsis,
                          ),
                  )
                  .toList() ??
              [],
          items: widget.list
              ?.map((T e) => DropdownMenuItem<T>(
                  value: e,
                  child: Text(
                    '$e',
                    overflow: TextOverflow.ellipsis,
                  )))
              .toList(),
          decoration: InputDecoration(
            filled: true,
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            hintText: widget.hintText,
            labelText: widget.above ? null : widget.labelText,
            prefixIcon: widget.prefixIcon,
            prefixIconConstraints:
                const BoxConstraints(maxHeight: 24, maxWidth: 24),
            contentPadding:
                const EdgeInsets.only(right: 16, left: 10, top: 12, bottom: 12),
          ),
        ),
      ],
    );
  }
}
