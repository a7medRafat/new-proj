import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';

class OnMayWayIcon extends StatelessWidget {
  const OnMayWayIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (_) => const YourDestinationScreen(),
        ),
      ),
      child: SvgPicture.asset('route'.toSvg),
    );
  }
}
