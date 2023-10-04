import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/features/widgets/cards/car/car_detail_widget.dart';

class CarDetailsWidget extends StatelessWidget {
  const CarDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CarDetailWidget(
          title: tr('car_type'),
          data: 'نيسان أكس تريل',
        ),
        const SizedBox(height: 40, child: VerticalDivider()),
        CarDetailWidget(
          title: tr('car_color'),
          data: 'أبيض',
        ),
        const SizedBox(height: 40, child: VerticalDivider()),
        CarDetailWidget(
          title: tr('car_plate'),
          data: 'ف ث ر 1345',
        ),
      ],
    );
  }
}
