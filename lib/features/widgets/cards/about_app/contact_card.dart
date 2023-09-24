import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class ContactCard extends StatelessWidget {
  const ContactCard(
      {super.key, required this.assetPath, required this.value, this.onTap});

  final VoidCallback? onTap;
  final String assetPath;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(assetPath),
          8.pw,
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
