import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.status});

  final int status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: status == 0
            ? Theme.of(context).colorScheme.secondary.withOpacity(0.1)
            : status == 1
                ? Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.color
                    ?.withOpacity(0.1)
                : Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.color
                    ?.withOpacity(0.1),
      ),
      child: Text(
        tr(status == 0
            ? 'closed'
            : status == 1
                ? 'open'
                : 'busy'),
        style: (status == 0
                ? Theme.of(context).textTheme.labelMedium
                : status == 1
                    ? Theme.of(context).textTheme.headlineMedium
                    : Theme.of(context).textTheme.labelSmall)
            ?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                fontWeight: FontWeight.w400),
      ),
    );
  }
}
