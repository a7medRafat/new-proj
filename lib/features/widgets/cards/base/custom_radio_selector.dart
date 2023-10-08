import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/checkbox_titled.dart';

class CustomRadioSelector extends StatelessWidget {
  const CustomRadioSelector(
      {super.key,
      required this.title,
      required this.price,
      required this.onSelect,
      this.selected = false,
      this.isCheckbox = false});

  final Function(String) onSelect;
  final bool selected;
  final bool isCheckbox;
  final String title;
  final num price;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onSelect(title),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          isCheckbox
              ? Expanded(
                  child: CheckboxTitled(
                    onTap: () => onSelect(title),
                    title: title,
                    selected: selected,
                  ),
                )
              : Row(
                  children: [
                    SvgPicture.asset(
                        (selected ? 'radio_selected' : 'radio').toSvg,
                        color: selected
                            ? Theme.of(context).colorScheme.secondary
                            : null),
                    8.pw,
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
          Text(
            '+ $price ${tr('rs')}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
