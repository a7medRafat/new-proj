import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class CustomButtonTab extends StatelessWidget {
  const CustomButtonTab(
      {super.key, required this.title, this.onTap, this.selected = false});

  final bool selected;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: selected
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).cardColor,
          border: selected
              ? null
              : Border.all(
                  color: Theme.of(context).dividerTheme.color ??
                      Colors.transparent),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: selected
              ? Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w500)
              : Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
