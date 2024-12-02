import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class TakePhotoPopUp extends StatelessWidget {
  final void Function()? takeImageOnPressed;
  final void Function()? pickImageOnPressed;

  const TakePhotoPopUp(
      {super.key, this.pickImageOnPressed, this.takeImageOnPressed});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.only(),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              tr('put_image'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
          ),
          const Close()
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: takeImageOnPressed,
                    title: tr('camera'),
                    assetPath: 'camera'.toSvg,
                    assetColor: Theme.of(context).cardColor,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: CustomButton(
                    onTap: pickImageOnPressed,
                    title: tr('gallery'),
                    assetPath: 'gallery'.toSvg,
                    assetColor: Theme.of(context).cardColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
