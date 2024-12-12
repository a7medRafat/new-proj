import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';

class RestaurantsIcons extends StatelessWidget {
  const RestaurantsIcons(
      {super.key, required this.carDelivering, required this.tableBooking});

  final bool? carDelivering;
  final bool? tableBooking;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (carDelivering ?? false) ...{
          SvgPicture.asset(
            'car'.toSvg,
            width: 14,
            height: 14,
          ),
          const SizedBox(width: 6),
        },
        if (tableBooking ?? false) ...{
          SvgPicture.asset(
            'booking'.toSvg,
            width: 14,
            height: 14,
          ),
          const SizedBox(width: 6),
        },
        SvgPicture.asset(
          'restaurant'.toSvg,
          width: 14,
          height: 14,
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}
