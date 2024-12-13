import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class LocationLabel extends StatelessWidget {
  const LocationLabel({super.key, required this.distance});
  final num distance;
  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        SvgPicture.asset('location'.toSvg),
        Text(
          '${distance.toStringAsFixed(2)} ${tr('km')}',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
