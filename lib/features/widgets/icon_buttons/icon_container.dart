import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class IconContainer extends StatelessWidget {
  const IconContainer(
      {super.key,
      required this.iconPath,
      this.iconColor,
      this.color,
      this.onTap,
      this.gradientColors,
      this.size = 45,
      this.isGradient = false});
  final String iconPath;
  final Color? color;
  final List<Color>? gradientColors;
  final Color? iconColor;
  final bool isGradient;
  final double size;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isGradient ? null : color ?? Theme.of(context).cardColor,
          gradient: isGradient
              ? LinearGradient(
                  colors: gradientColors!,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          iconPath,
          color: iconColor ??
              (color == Theme.of(context).primaryColor
                  ? Theme.of(context).cardColor
                  : null),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
