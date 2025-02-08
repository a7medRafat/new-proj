import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/more/more_card.dart';

class MoreGroupWidget extends StatelessWidget {
  const MoreGroupWidget(
      {super.key, this.assetPath, this.title, required this.cards});

  final String? assetPath;
  final String? title;
  final List<MoreCard> cards;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardColor,
        border: Border.all(color: ColorsManager.surface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null && assetPath != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                color: ColorsManager.surface,
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    assetPath!.toSvg,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    tr(title!),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ...cards.map((card) => card),
        ],
      ),
    );
  }
}
