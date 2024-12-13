import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailsRow extends StatelessWidget {
  const DetailsRow(
      {super.key,
      required this.title,
      required this.data,
      this.dataStyle,
      this.languageCode,
      this.isSecondaryColor = false,
      this.isGreenColor = false,
      this.withBackground = false,
      this.isClickableLauncher = false,
      this.isScreenshot = false,
      this.dataAssetPath});

  final String title;
  final String data;
  final String? languageCode;
  final TextStyle? dataStyle;
  final String? dataAssetPath;
  final bool isSecondaryColor;
  final bool isGreenColor;
  final bool withBackground;
  final bool isClickableLauncher;
  final bool isScreenshot;

  _launch() async {
    launchUrl(Uri.tryParse('tel://$data')!);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isClickableLauncher ? _launch : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: withBackground
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (dataAssetPath != null) ...{
                  SvgPicture.asset(dataAssetPath!.toSvg,
                      height: 16,
                      width: 16,
                      colorFilter: ColorFilter.mode(
                        ColorsManager.primaryColor,
                        BlendMode.srcIn,
                      )),
                  const SizedBox(width: 8)
                },
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
            Row(
              children: [
                Directionality(
                  textDirection: data.contains('+') || data.contains('#')
                      ? TextDirection.ltr
                      : (languageCode ?? context.locale.languageCode) == 'en'
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                  child: Text(
                    data,
                    style: dataStyle ??
                        (isGreenColor
                                ? Theme.of(context).textTheme.headlineMedium
                                : isSecondaryColor
                                    ? Theme.of(context).textTheme.labelMedium
                                    : Theme.of(context).textTheme.bodyLarge)
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
