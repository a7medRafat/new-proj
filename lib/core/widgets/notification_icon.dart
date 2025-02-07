import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';

class NotificationIcon extends StatelessWidget {
  final bool? isRead;
  const NotificationIcon({super.key, required this.isRead});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      (isRead == true ? 'notifications' : 'bell-notification').toSvg,
    );
  }
}
