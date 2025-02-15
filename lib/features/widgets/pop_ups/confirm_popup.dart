import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class ConfirmPopUp extends StatelessWidget {
  const ConfirmPopUp(
      {super.key, required this.title, this.onConfirm, this.subTitle});
  final String? subTitle;
  final String title;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Text(
            subTitle ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          if (subTitle != null) const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  onTap: onConfirm,
                  title: tr('yes'),
                  isDynamic: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton(
                  onTap: () => Navigator.of(context).pop(),
                  title: tr('cancel'),
                  onlyBorder: true,
                  isDynamic: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
