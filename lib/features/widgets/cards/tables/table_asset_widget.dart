import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/values_via_data.dart';

class TableAssetWidget extends StatelessWidget {
  const TableAssetWidget({super.key, required this.membersNum});

  final int membersNum;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(getTableAsset(membersNum)),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            shape: BoxShape.circle,
          ),
          child: Text(
            membersNum.toString(),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
