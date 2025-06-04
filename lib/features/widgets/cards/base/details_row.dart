// import 'package:easy_localization/easy_localization.dart' hide TextDirection;
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:jai/core/utils/colors.dart';
// import 'package:jai/core/utils/dimensions.dart';
// import 'package:jai/core/utils/utils.dart';
// import 'package:url_launcher/url_launcher.dart';

// class DetailsRow extends StatelessWidget {
//   const DetailsRow(
//       {super.key,
//       required this.title,
//       required this.data,
//       this.dataStyle,
//       this.languageCode,
//       this.isSecondaryColor = false,
//       this.isGreenColor = false,
//       this.withBackground = false,
//       this.isClickableLauncher = false,
//       this.isScreenshot = false,
//       this.dataAssetPath});

//   final String title;
//   final String data;
//   final String? languageCode;
//   final TextStyle? dataStyle;
//   final String? dataAssetPath;
//   final bool isSecondaryColor;
//   final bool isGreenColor;
//   final bool withBackground;
//   final bool isClickableLauncher;
//   final bool isScreenshot;

//   _launch() async {
//     launchUrl(Uri.tryParse('tel://$data')!);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: isClickableLauncher ? _launch : null,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 4),
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//         decoration: withBackground
//             ? BoxDecoration(
//                 borderRadius: BorderRadius.circular(4),
//                 color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
//               )
//             : null,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Row(
//               children: [
//                 if (dataAssetPath != null) ...{
//                   SvgPicture.asset(dataAssetPath!.toSvg,
//                       height: 16,
//                       width: 16,
//                       colorFilter: ColorFilter.mode(
//                         ColorsManager.primaryColor,
//                         BlendMode.srcIn,
//                       )),
//                   const SizedBox(width: 8)
//                 },
//                 Text(
//                   title,
//                   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                       fontSize: Dimensions.FONT_SIZE_DEFAULT,
//                       fontWeight: FontWeight.w400),
//                 ),
//               ],
//             ),
//             Row(
//               children: [
//                 Directionality(
//                   textDirection: data.contains('+') || data.contains('#')
//                       ? TextDirection.ltr
//                       : (languageCode ?? context.locale.languageCode) == 'en'
//                           ? TextDirection.ltr
//                           : TextDirection.rtl,
//                   child: Text(
//                     data,
//                     style: dataStyle ??
//                         (isGreenColor
//                                 ? Theme.of(context).textTheme.headlineMedium
//                                 : isSecondaryColor
//                                     ? Theme.of(context).textTheme.labelMedium
//                                     : Theme.of(context).textTheme.bodyLarge)
//                             ?.copyWith(
//                                 fontSize: Dimensions.FONT_SIZE_DEFAULT,
//                                 fontWeight: FontWeight.w700),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailsRow extends StatelessWidget {
  const DetailsRow({
    super.key,
    required this.title,
    required this.data,
    this.dataStyle,
    this.languageCode,
    this.isSecondaryColor = false,
    this.isGreenColor = false,
    this.withBackground = false,
    this.isClickableLauncher = false,
    this.isScreenshot = false,
    this.dataAssetPath,
  });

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

  Future<void> _launch() async {
    final Uri? uri = Uri.tryParse('tel://$data');
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  TextDirection _getTextDirection(BuildContext context) {
    if (data.contains('+') || data.contains('#')) {
      return TextDirection.ltr;
    }
    return (languageCode ?? context.locale.languageCode) == 'en'
        ? TextDirection.ltr
        : TextDirection.rtl;
  }

  TextStyle _getTextStyle(BuildContext context) {
    if (isGreenColor) {
      return Theme.of(context).textTheme.headlineMedium!;
    } else if (isSecondaryColor) {
      return Theme.of(context).textTheme.labelMedium!;
    } else {
      return Theme.of(context).textTheme.bodyLarge!;
    }
  }

  @override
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
            // Title Section
            Flexible(
              flex: 2, // يعطي الأولوية للعنوان
              child: _buildTitleRow(context),
            ),
            const SizedBox(width: 8), // مسافة بين العنوان والبيانات
            // Data Section
            Flexible(
              flex: 3, // يعطي الأولوية للبيانات
              child: _buildDataRow(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    return Row(
      children: [
        if (dataAssetPath != null) ...{
          SvgPicture.asset(
            dataAssetPath!.toSvg,
            height: 16,
            width: 16,
            colorFilter: ColorFilter.mode(
              ColorsManager.primaryColor,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 8),
        },
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400,
              ),
        ),
      ],
    );
  }

  Widget _buildDataRow(BuildContext context) {
    return Directionality(
      textDirection: _getTextDirection(context),
      child: Text(
        data,
        style: (dataStyle ?? _getTextStyle(context)).copyWith(
          fontSize: Dimensions.FONT_SIZE_DEFAULT,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
