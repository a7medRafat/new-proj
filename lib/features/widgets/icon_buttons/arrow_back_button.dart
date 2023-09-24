import 'package:flutter/material.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';

class ArrowBackButton extends StatelessWidget {
  const ArrowBackButton(
      {Key? key,
      this.isSuccessColor = false,
      this.hasShadow = false,
      this.fromNav = false,
      this.color})
      : super(key: key);
  final bool isSuccessColor;
  final bool hasShadow;
  final bool fromNav;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconContainer(
      hasShadow: hasShadow,
      iconPath: 'arrow_back'.toSvg,
      onTap: () => Navigator.pop(context),
      iconColor: color ??
          (isSuccessColor
              ? Theme.of(context).textTheme.labelMedium?.color
              : null),
      color: color?.withOpacity(0.1) ??
          (isSuccessColor
              ? Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.color
                  ?.withOpacity(0.15)
              : Theme.of(context).scaffoldBackgroundColor),
    );
  }
}
