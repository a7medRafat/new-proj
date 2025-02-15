import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';

class OnMayWayIcon extends StatelessWidget {
  const OnMayWayIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final String imagePath = (context.locale.languageCode == 'ar')
        ? 'route_ar'.toPng
        : 'route'.toPng;

    return GestureDetector(
        onTap: () => Navigator.of(context).push(
              CupertinoPageRoute(builder: (_) => const YourDestinationScreen()),
            ),
        child: Image.asset(
          imagePath,
          width: 70.0,
          height: 50.0,
        ));
  }
}
