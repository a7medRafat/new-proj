import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';

class OrderTypeCard extends StatelessWidget {
  const OrderTypeCard({
    super.key,
    required this.assetPath,
    required this.textStyle,
    required this.title,
    this.onTap,
  });

  final String assetPath;
  final String title;
  final TextStyle textStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        spacing: 6,
        children: [
          IconContainer(
            onTap: onTap,
            height: 64,
            width: 64,
            iconPath: assetPath,
            isGradient: true,
            gradientColors: [
              textStyle.color!.withValues(alpha: 0.75),
              textStyle.color!,
            ],
          ),
          const SizedBox(height: 6),
          Text(title,
              style: textStyle.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }
}
