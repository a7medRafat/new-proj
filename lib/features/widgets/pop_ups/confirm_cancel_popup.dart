import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class ConfirmCancelPopUp extends StatelessWidget {
  const ConfirmCancelPopUp({super.key, this.onConfirm, this.isDelete = false});

  final VoidCallback? onConfirm;
  final bool isDelete;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr(isDelete ? 'sure_delete_notifications' : 'sure_cancel'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          20.ph,
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  onTap: onConfirm,
                  title: tr('yes'),
                  isDynamic: true,
                ),
              ),
              10.pw,
              Expanded(
                child: CustomButton(
                  onTap: () {
                    Navigator.pop(context);
                    if (!isDelete) {
                      Navigator.pop(context);
                    }
                  },
                  title: tr('cancel'),
                  isDynamic: true,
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
