import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.isReceiving});

  final bool isReceiving;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: isReceiving == true
              ? Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.color
                  ?.withOpacity(0.1)
              : Theme.of(context).colorScheme.secondary.withOpacity(0.1)),
      child: Text(
        tr(isReceiving ? 'open' : 'closed'),
        style: (isReceiving
                ? Theme.of(context).textTheme.headlineMedium
                : Theme.of(context).textTheme.labelMedium)
            ?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                fontWeight: FontWeight.w400),
      ),
    );
  }
}
