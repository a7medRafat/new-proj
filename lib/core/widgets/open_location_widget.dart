import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class OpenLocationWidget extends StatelessWidget {
  const OpenLocationWidget({super.key, required this.onClick});

  final Function()? onClick;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'open_location'.toPng,
              height: 250,
              cacheHeight: 250.cacheSize(context),
            ),
            const SizedBox(height: 16),
            Text(
              tr('hey_there'),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ).tr(),
            const SizedBox(height: 8),
            Text(
              tr('location_validation'),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              onTap: onClick,
              title: tr('get_location'),
            ),
          ],
        ),
      ),
    );
  }
}
