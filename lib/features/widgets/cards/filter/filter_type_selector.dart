import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class FilterTypeSelector extends StatelessWidget {
  const FilterTypeSelector(
      {super.key, required this.title, this.onTap, this.selected = false});

  final bool selected;
  final String title;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: selected
              ? ColorsManager.secondaryColor
              : Theme.of(context).cardColor,
          border: Border.all(
              color: selected
                  ? Colors.transparent
                  : Theme.of(context).disabledColor.withValues(alpha: 0.5)),
        ),
        child: Text(
          title,
          style: (selected
                  ? Theme.of(context).textTheme.displaySmall
                  : Theme.of(context).textTheme.displayMedium)
              ?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
