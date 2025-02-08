import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
        child: Image.asset(
          context.locale.languageCode == 'ar'
              ? 'route_ar'.toPng
              : 'route'.toPng,
          width: 70.0,
          height: 50.0,
        ));
  }
}
