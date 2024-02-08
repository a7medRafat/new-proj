import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:quiver/strings.dart';
import 'package:vibration/vibration.dart';

class CustomButton extends StatelessWidget {
  const CustomButton(
      {super.key,
      required this.title,
      this.assetPath,
      this.textStyle,
      this.onTap,
      this.color,
      this.assetColor,
      this.withArrow = false,
      this.onlyBorder = false,
      this.isDynamic = false,
      this.hasVibration = false,
      this.isSmall = false,
      this.withShadow = false});
  final String title;
  final String? assetPath;
  final Function()? onTap;
  final bool withArrow;
  final bool withShadow;
  final bool onlyBorder;
  final bool isDynamic;
  final bool isSmall;
  final bool hasVibration;
  final Color? color;
  final Color? assetColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: hasVibration && onTap != null
          ? () async {
              if (await Vibration.hasVibrator() ?? false) {
                Vibration.vibrate(duration: 100);
              }
              onTap!();
            }
          : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
            vertical: isSmall
                ? Dimensions.PADDING_SIZE_DEFAULT
                : isDynamic
                    ? Dimensions.PADDING_SIZE_SOME_EXTRA_SMALL
                    : Dimensions.PADDING_SIZE_DEFAULT,
            horizontal:
                isSmall ? Dimensions.PADDING_SIZE_SUPER_EXTRA_LARGE : 0),
        width: isDynamic ? null : double.infinity,
        decoration: BoxDecoration(
          color: color ??
              (onlyBorder
                  ? Theme.of(context).cardColor
                  : Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(30),
          border: onlyBorder
              ? Border.all(color: Theme.of(context).dividerTheme.color??Colors.transparent)
              : null,
        ),
        alignment: isDynamic ? null : Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isNotBlank(assetPath)) ...{
              SvgPicture.asset(
                assetPath!,
                height: 24,
                width: 24,
                color: assetColor,
              ),
              8.pw,
            },
            Text(
              title,
              style: textStyle ??
                  (onlyBorder
                      ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          fontWeight: FontWeight.w700)
                      : Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          fontWeight: FontWeight.w700)),
            ),
            if (withArrow) ...{
              12.pw,
              const Icon(Icons.arrow_forward),
            },
          ],
        ),
      ),
    );
  }
}
