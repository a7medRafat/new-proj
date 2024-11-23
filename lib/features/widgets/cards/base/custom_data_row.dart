import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class CustomDataRow extends StatelessWidget {
  const CustomDataRow(
      {super.key,
      required this.title,
      this.data,
      this.tileWidget,
      this.isLast = false});

  final String title;
  final String? data;
  final Widget? tileWidget;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400),
            ),
            tileWidget ??
                Text(
                  data ?? '',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
          ],
        ),
        if (!isLast) const Divider(),
      ],
    );
  }
}
