import 'package:flutter/cupertino.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({Key? key, this.hasShadow = false})
      : super(key: key);
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    return IconContainer(
      hasShadow: hasShadow,
      iconPath: 'notification'.toSvg,
      // onTap: () => Navigator.push(
      //   context,
      //   CupertinoPageRoute(
      //     builder: (_) => const NotificationsScreen(),
      //     settings: const RouteSettings(name: NotificationsScreen.routName),
      //   ),
      // ),
    );
  }
}
