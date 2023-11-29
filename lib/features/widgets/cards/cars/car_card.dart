import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/car/car_detail_widget.dart';
import 'package:jai/models/car_model.dart';
import 'package:vibration/vibration.dart';

class CarCard extends StatelessWidget {
  const CarCard(
      {super.key,
      this.selector = false,
      this.selected = false,
      this.onTap,
      this.onUpdate,
      required this.car,
      required this.onDelete});

  final bool selector;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onUpdate;
  // final VoidCallback? onDelete;
  final CarModel car;
  final Function(int) onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Slidable(
        enabled: !selector,
        key: ValueKey(car.id!.toString()),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  if (await Vibration.hasVibrator() ?? false) {
                    Vibration.vibrate(duration: 100);
                  }
                  onDelete(car.id!);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(20),
                    // borderRadius: BorderRadius.horizontal(
                    //   left: context.locale.languageCode == 'ar'
                    //       ? const Radius.circular(20)
                    //       : const Radius.circular(0),
                    //   right: context.locale.languageCode == 'en'
                    //       ? const Radius.circular(20)
                    //       : const Radius.circular(0),
                    // ),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'delete'.toSvg,
                        color: Theme.of(context).cardColor,
                      ),
                      6.ph,
                      Text(
                        tr('delete'),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
              CachedNetworkImage(
                imageUrl: car.images?.first.imagePath ?? '',
                height: 108,
                width: 108,
                fit: BoxFit.cover,
                imageBuilder: (context, imageProvider) => Container(
                  height: 108,
                  width: 108,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    const CupertinoActivityIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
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
                          data: car.type ?? '',
                        ),
                        CarDetailWidget(
                          title: tr('car_color'),
                          data: car.color ?? '',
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
                          data: car.plate ?? '',
                        ),
                        if (!selector)
                          TextButton(
                            onPressed: onUpdate,
                            child: Text(
                              tr('edit'),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700),
                            ),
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
      ),
    );
  }
}
