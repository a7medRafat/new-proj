import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class MoreCircleCard extends StatelessWidget {
  const MoreCircleCard(
      {super.key, required this.assetPath, required this.title, this.onTap});

  final String assetPath;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: const BoxDecoration(
              color: ColorsManager.surface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(assetPath.toSvg),
          ),
          const SizedBox(height: 8),
          Text(
            tr(title),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400),
          )
        ],
      ),
    );
  }
}
