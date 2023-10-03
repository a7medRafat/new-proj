import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard(
      {super.key,
      required this.index,
      this.newNotification = false,
      required this.onDelete,
      this.slidable = false});

  final bool newNotification;
  final bool slidable;
  final int index;
  final Function(int) onDelete;

  @override
  Widget build(BuildContext context) {
    return slidable
        ? Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Slidable(
              key: ValueKey(index.toString()),
              closeOnScroll: true,
              endActionPane: ActionPane(
                motion: const BehindMotion(),
                children: [
                  // SlidableAction(
                  //   onPressed: (_) {},
                  //   borderRadius: BorderRadius.horizontal(
                  //     left: context.locale.languageCode == 'ar'
                  //         ? const Radius.circular(20)
                  //         : const Radius.circular(0),
                  //     right: context.locale.languageCode == 'en'
                  //         ? const Radius.circular(20)
                  //         : const Radius.circular(0),
                  //   ),
                  //   backgroundColor: Theme.of(context).colorScheme.secondary,
                  //   foregroundColor: Theme.of(context).cardColor,
                  //   icon: Icons.delete_outline,
                  //   label: tr('delete'),
                  // ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        print('kajsdlksaj ${index}');
                        onDelete(index);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.horizontal(
                            left: context.locale.languageCode == 'ar'
                                ? const Radius.circular(20)
                                : const Radius.circular(0),
                            right: context.locale.languageCode == 'en'
                                ? const Radius.circular(20)
                                : const Radius.circular(0),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'delete'.toSvg,
                              color: Theme.of(context).cardColor,
                            ),
                            6.ph,
                            Text(
                              tr('delete'),
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset('notification_logo'.toSvg),
                    8.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "لوريم إيبسوم طريقة لكتابة النصوص في النشر والتصميم الجرافيكي",
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                          ),
                          4.ph,
                          Row(
                            children: [
                              SvgPicture.asset('time'.toSvg),
                              6.pw,
                              Text(
                                "25 Sep, 2022, 9:45 AM",
                                textDirection: TextDirection.ltr,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        fontWeight: FontWeight.w400),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (newNotification) ...{
                      8.pw,
                      SvgPicture.asset('new_notification'.toSvg),
                    },
                  ],
                ),
              ),
            ),
          )
        : Dismissible(
            // Specify the direction to swipe and delete
            direction: DismissDirection.endToStart,
            key: ValueKey(index.toString()),
            onDismissed: (direction) {
              print('kajsdlksaj ${index}');
              onDelete(index);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset('notification_logo'.toSvg),
                  8.pw,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "لوريم إيبسوم طريقة لكتابة النصوص في النشر والتصميم الجرافيكي",
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                        ),
                        4.ph,
                        Row(
                          children: [
                            SvgPicture.asset('time'.toSvg),
                            6.pw,
                            Text(
                              "25 Sep, 2022, 9:45 AM",
                              textDirection: TextDirection.ltr,
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                      fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (newNotification) ...{
                    8.pw,
                    SvgPicture.asset('new_notification'.toSvg),
                  },
                ],
              ),
            ),
          );
  }
}
