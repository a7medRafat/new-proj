import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/features/widgets/cards/car/car_detail_widget.dart';
import 'package:jai/models/car_model.dart';

class CarDetailsWidget extends StatelessWidget {
  const CarDetailsWidget({super.key, required this.car});

  final CarModel car;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CarDetailWidget(
          title: tr('car_type'),
          data: car.type ?? '',
        ),
        const SizedBox(height: 40, child: VerticalDivider()),
        CarDetailWidget(
          title: tr('car_color'),
          data: car.color?.data ?? '',
        ),
        const SizedBox(height: 40, child: VerticalDivider()),
        CarDetailWidget(
          title: tr('car_plate'),
          data: car.plate ?? '',
        ),
      ],
    );
  }
}
