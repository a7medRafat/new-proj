import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/checkbox_titled.dart';

class RadioSelectorWidget extends StatelessWidget {
  const RadioSelectorWidget(
      {super.key,
      this.onTap,
      this.price,
      required this.id,
      required this.title,
      this.selected = false,
      this.isCheckbox = false});

  final int id;
  final String title;
  final bool selected;
  final Function(int)? onTap;
  final bool isCheckbox;
  final num? price;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap!(id),
      child: Row(
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          isCheckbox
              ? Expanded(
                  child: CheckboxTitled(
                    onTap: () => onTap!(id),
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
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
          if (price != null) ...{
            const SizedBox(width: 8),
            Text(
              '(+$price ${tr('rs')})',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  fontWeight: FontWeight.w400),
            ),
          }
        ],
      ),
    );
  }
}
