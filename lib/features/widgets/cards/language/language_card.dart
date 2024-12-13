import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class LanguageCard extends StatelessWidget {
  const LanguageCard(
      {super.key,
      required this.title,
      required this.assetPath,
      this.onTap,
      this.selected = false});

  final VoidCallback? onTap;
  final String title;
  final String assetPath;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Theme.of(context)
              .colorScheme
              .surface
              .withValues(alpha: selected ? 1 : 0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SvgPicture.asset(assetPath.toSvg),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
            SvgPicture.asset((selected ? 'radio_selected' : 'radio').toSvg),
          ],
        ),
      ),
    );
  }
}
