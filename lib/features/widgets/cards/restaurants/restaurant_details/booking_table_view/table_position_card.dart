import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class TablePositionCard extends StatelessWidget {
  const TablePositionCard(
      {super.key, required this.title, this.selected = false, this.onTap});

  final String title;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? ColorsManager.primaryTeal.withValues(alpha: 0.1)
                : ColorsManager.surface.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(
                    color: ColorsManager.primaryTeal,
                  )
                : null,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }
}
