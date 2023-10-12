import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/car/car_detail_widget.dart';

class CarCard extends StatelessWidget {
  const CarCard(
      {super.key,
      this.selector = false,
      this.selected = false,
      this.onTap,
      this.onUpdate,
      this.onDelete});

  final bool selector;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onUpdate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          top: 8,
          bottom: 8,
          left: context.locale.languageCode == 'ar' ? 20 : 8,
          right: context.locale.languageCode == 'en' ? 20 : 8,
        ),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
          border: Border.all(
              width: 1.5,
              color: selected && selector
                  ? Theme.of(context).colorScheme.secondary
                  : Colors.transparent),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'car'.toImage,
                height: 108,
                width: 108,
                fit: BoxFit.cover,
              ),
            ),
            16.pw,
            Expanded(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CarDetailWidget(
                        title: tr('car_type'),
                        data: 'نيسان أكس تريل',
                      ),
                      CarDetailWidget(
                        title: tr('car_color'),
                        data: 'أبيض',
                      ),
                    ],
                  ),
                  4.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CarDetailWidget(
                        title: tr('car_plate'),
                        data: 'ف ث ر 1345',
                      ),
                      if (!selector)
                        Row(
                          children: [
                            InkWell(
                                onTap: onUpdate,
                                child: SvgPicture.asset('edit_circle'.toSvg)),
                            4.pw,
                            InkWell(
                                onTap: onDelete,
                                child: SvgPicture.asset('delete_circle'.toSvg)),
                          ],
                        ),
                    ],
                  ),
                  12.ph,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
