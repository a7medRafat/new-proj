import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';

class OnMyWayBanner extends StatelessWidget {
  const OnMyWayBanner({super.key, required this.isClickable});
  final bool isClickable;

  @override
  Widget build(BuildContext context) {
    return InkWell(
        // ignore: unnecessary_null_comparison
        onTap: () => isClickable != null
            ? Navigator.push(
                context,
                CupertinoPageRoute(
                    builder: (_) => const YourDestinationScreen()))
            : null,
        child: Image.asset(
          context.locale.languageCode == 'ar'
              ? 'on_your_way_ar_img'.toPng
              : 'on_your_way_img'.toPng,
          width: double.infinity,
        ));
  }
}
