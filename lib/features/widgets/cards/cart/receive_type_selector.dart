import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class ReceiveTypeSelector extends StatelessWidget {
  const ReceiveTypeSelector(
      {super.key, required this.title, this.selected = false, this.onTap});

  final String title;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        height: 48,
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? Border.all(color: Theme.of(context).colorScheme.secondary)
              : null,
          color: selected
              ? Theme.of(context).colorScheme.secondary.withOpacity(0.2)
              : Theme.of(context).cardColor,
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: (selected
                  ? Theme.of(context).textTheme.bodySmall
                  : Theme.of(context).textTheme.labelLarge)
              ?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
