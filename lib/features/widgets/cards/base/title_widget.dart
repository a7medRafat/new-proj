import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class TitleWidget extends StatelessWidget {
  const TitleWidget({super.key, required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              fontWeight: FontWeight.w700),
        ),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            child: Text(
              tr('show_all'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.underline),
            ),
          ),
      ],
    );
  }
}
