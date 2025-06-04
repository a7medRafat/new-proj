import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class ReceiveTypeSelector extends StatelessWidget {
  const ReceiveTypeSelector(
      {super.key,
      required this.title,
      required this.assetPath,
      this.selected = false,
      this.onTap});

  final String title;
  final String assetPath;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 102,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: selected ? null : Theme.of(context).cardColor,
          gradient: selected
              ? LinearGradient(
                  colors: [
                    ColorsManager.primaryTeal.withValues(alpha: 0.75),
                    ColorsManager.primaryTeal,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              assetPath,
              colorFilter: ColorFilter.mode(
                  selected
                      ? Theme.of(context).cardColor
                      : ColorsManager.primaryTeal,
                  BlendMode.srcIn),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: (selected
                      ? Theme.of(context).textTheme.displaySmall
                      : Theme.of(context).textTheme.labelLarge)
                  ?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
