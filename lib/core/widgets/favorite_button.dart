import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/utils.dart';

class FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final Color unSelectedColor;
  final Function() onPressed;

  const FavoriteButton({
    required super.key,
    required this.isFavorite,
    required this.onPressed,
    required this.unSelectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: ValueKey(super.key),
      iconSize: 20,
      onPressed: onPressed,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: SvgPicture.asset(
          isFavorite ? 'favorite_filled'.toSvg : 'favorite'.toSvg,
          height: 12,
          width: 12,
          colorFilter: ColorFilter.mode(
            isFavorite ? ColorsManager.secondaryColor : unSelectedColor,
            BlendMode.srcIn,
          ),
          key: ValueKey(
              super.key), // Ensures the widget rebuilds when the state changes.
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
