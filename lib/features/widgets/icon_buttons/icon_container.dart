import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class IconContainer extends StatelessWidget {
  const IconContainer(
      {Key? key,
      required this.iconPath,
      this.hasShadow = false,
      this.iconColor,
      this.color,
      this.height,
      this.width,
      this.onTap,
      this.isGradient = false})
      : super(key: key);
  final String iconPath;
  final bool hasShadow;
  final Color? color;
  final Color? iconColor;
  final bool isGradient;
  final double? height;
  final double? width;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height ?? 45,
        width: width ?? 45,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).backgroundColor),
          color: isGradient
              ? null
              : color ?? Theme.of(context).scaffoldBackgroundColor,
          boxShadow: hasShadow
              ? [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.07),
                    offset: const Offset(12, 26),
                    blurRadius: 50,
                  ),
                ]
              : null,
          gradient: isGradient
              ? LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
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
                  ? Theme.of(context).scaffoldBackgroundColor
                  : null),
        ),
      ),
    );
  }
}
