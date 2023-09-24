import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class DrawerCard extends StatelessWidget {
  const DrawerCard(
      {super.key, required this.assetPath, required this.title, this.onTap});

  final String assetPath;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                assetPath.toSvg,
                matchTextDirection: true,
              ),
              8.pw,
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w400),
              ),
            ],
          ),
          SvgPicture.asset(
            'arrow_profile'.toSvg,
            matchTextDirection: true,
          ),
        ],
      ),
    );
  }
}
