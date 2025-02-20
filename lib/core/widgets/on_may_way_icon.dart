import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
          width: 60.0,
          height: 35.0,
        )
            .animate(
              delay: 5000.ms,
              onPlay: (controller) => controller.repeat(reverse: true),
            )
            .fade(duration: 1500.ms, begin: .7, end: 1)
            .scale(
              delay: 200.ms,
              duration: 500.ms,
            ));
  }
}
