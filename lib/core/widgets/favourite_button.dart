import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/utils.dart';

class FavoriteButton extends StatelessWidget {
  final bool isFavourite;
  final Color unSelectedColor;
  final Function() onPressed;

  const FavoriteButton({
    super.key,
    required this.isFavourite,
    required this.onPressed,
    required this.unSelectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 20,
      onPressed: onPressed,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: SvgPicture.asset(
          isFavourite ? 'favourite_filled'.toSvg : 'favourite'.toSvg,
          height: 12,
          width: 12,
          colorFilter: ColorFilter.mode(
            isFavourite ? ColorsManager.secondaryColor : unSelectedColor,
            BlendMode.srcIn,
          ),
          key: ValueKey(
              isFavourite), // Ensures the widget rebuilds when the state changes.
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
