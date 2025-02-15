import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class ConfirmDeliveredPopUp extends StatelessWidget {
  const ConfirmDeliveredPopUp({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr('sure_delivered'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  onTap: () => Navigator.of(context).pop(),
                  title: tr('yes'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton(
                  onTap: () => Navigator.of(context).pop(),
                  title: tr('cancel'),
                  onlyBorder: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
