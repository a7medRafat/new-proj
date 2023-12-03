import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/models/meal_size_model.dart';

class MealSizesWidget extends StatelessWidget {
  const MealSizesWidget(
      {super.key,
      required this.title,
      required this.onSelect,
      required this.sizes,
      this.selectedSize});

  final String title;
  final Function(int) onSelect;
  final MealSizeModel? selectedSize;
  final List<MealSizeModel> sizes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        12.ph,
        ...sizes.map((size) => Column(
              children: [
                RadioSelectorWidget(
                  onTap: onSelect,
                  title: size.name ?? '',
                  price: size.offerPrice == 0 ? size.price : size.offerPrice,
                  selected: selectedSize?.id == size.id,
                  id: size.id!,
                ),
                10.ph,
              ],
            )),
        // RadioSelectorWidget(
        //   onTap: onSelect,
        //   title: tr('small'),
        //   price: 0,
        //   selected: selectedSize == tr('small'),
        // ),
        // 10.ph,
        // RadioSelectorWidget(
        //   onTap: onSelect,
        //   title: tr('medium'),
        //   price: 10,
        //   selected: selectedSize == tr('medium'),
        // ),
        // 10.ph,
        // RadioSelectorWidget(
        //   onTap: onSelect,
        //   title: tr('large'),
        //   price: 20,
        //   selected: selectedSize == tr('large'),
        // ),
      ],
    );
  }
}
