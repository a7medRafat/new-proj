import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class MoreCard extends StatelessWidget {
  const MoreCard(
      {super.key,
      required this.title,
      this.assetPath,
      this.onTap,
      this.isRed = false,
      this.isLast = false,
      this.withoutIcon = false});

  final String title;
  final String? assetPath;
  final bool withoutIcon;
  final bool isRed;
  final VoidCallback? onTap;
  final bool isLast;

  TextStyle _getTextStyle(BuildContext context, bool isRed) {
    return (isRed
            ? Theme.of(context).textTheme.bodySmall
            : Theme.of(context).textTheme.bodyLarge)!
        .copyWith(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            fontWeight: FontWeight.w400);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  tr(title),
                  style: _getTextStyle(context, isRed),
                ),
                if (!withoutIcon)
                  SvgPicture.asset((assetPath ?? 'arrow_profile').toSvg,
                      matchTextDirection: true),
              ],
            ),
          ),
          Divider(
            height: isLast ? 0 : 1, // Adjust height for non-last items.
            color: Theme.of(context).dividerTheme.color?.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
