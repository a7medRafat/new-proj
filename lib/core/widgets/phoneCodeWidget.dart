import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class PhoneCodeWidget extends StatelessWidget {
  const PhoneCodeWidget({super.key, this.fillColor, this.fontSize});

  final Color? fillColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: fillColor ?? ColorsManager.scaffoldBackgroundColor,
        borderRadius:
            BorderRadius.circular(8), // Optional: Adjust for your design
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            tr('saudi_code'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: fontSize ?? Dimensions.FONT_SIZE_LARGE,
                ),
          ),
          const SizedBox(width: 4),
          SvgPicture.asset(
            'arabic'.toSvg,
            height: 13,
            width: 13,
            fit: BoxFit.scaleDown,
          ),
        ],
      ),
    );
  }
}
