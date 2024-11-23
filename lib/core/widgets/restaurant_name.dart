import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class RestaurantName extends StatelessWidget {
  const RestaurantName(
      {super.key, required this.branchName, required this.maxLine});
  final String? branchName;
  final int maxLine;
  @override
  Widget build(BuildContext context) {
    return Text(
      branchName ?? '',
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: Dimensions.FONT_SIZE_DEFAULT,
            fontWeight: FontWeight.w700,
          ),
      overflow: TextOverflow.ellipsis,
      maxLines: maxLine,
      softWrap: true,
    );
  }
}
