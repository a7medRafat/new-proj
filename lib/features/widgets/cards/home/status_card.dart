import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.isReceiving});

  final bool isReceiving;

  @override
  Widget build(BuildContext context) {
    return !isReceiving
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).colorScheme.secondary),
            child: Text(
              tr('closed'),
              style: (Theme.of(context).textTheme.labelMedium)?.copyWith(
                  color: Colors.white,
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400),
            ),
          )
        : const SizedBox.shrink();
  }
}
