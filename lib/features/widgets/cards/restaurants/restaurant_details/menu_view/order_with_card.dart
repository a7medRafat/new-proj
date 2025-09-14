import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';

class OrderTogetherCard extends StatefulWidget {
  const OrderTogetherCard({
    required super.key,
    required this.id,
    required this.title,
    required this.price,
    required this.onSelected,
    required this.imagePath,
    this.initialQuantity = 0,
  });

  final String imagePath;
  final String title;
  final int id;
  final num price;
  final int initialQuantity;
  final Function(AddMealToCartParams, bool) onSelected;

  @override
  State<OrderTogetherCard> createState() => _OrderTogetherCardState();
}

class _OrderTogetherCardState extends State<OrderTogetherCard> {
  bool _added = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    // لو جاي من الكارت قبل كده، نعمل pre-fill
    if (widget.initialQuantity > 0) {
      _added = true;
      _quantity = widget.initialQuantity;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      height: 260.h,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            offset: const Offset(0, 0),
            blurRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                shape: BoxShape.rectangle,
                color: Theme.of(context).primaryColor.withValues(alpha: 0.04),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.02),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CachedNetworkImage(
                  imageUrl: widget.imagePath,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(
                    child: const SizedBox(
                      height: 20.0,
                      width: 40,
                      child: AppProgressBar(),
                    ),
                  ),
                  errorWidget: (context, url, error) =>
                  const Icon(Icons.error),
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  left: 8.0,
                  right: 8.0,
                  bottom: 8.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.start,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w400),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                    const Spacer(),
                    Column(
                      spacing: 4,
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.price} ${tr('rs')}',
                          textAlign: TextAlign.start,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.bold),
                        ),
                        if (!_added)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: InkWell(
                              onTap: () {
                                _added = true;
                                setState(() {});
                                widget.onSelected(
                                  AddMealToCartParams(
                                    id: widget.id,
                                    quantity: _quantity,
                                    price: widget.price,
                                  ),
                                  true,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 2, horizontal: 8),
                                margin:
                                const EdgeInsets.symmetric(horizontal: 24),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: ColorsManager.whiteColor,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: ColorsManager.primaryTeal,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    tr('add'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700,
                                      color: ColorsManager.primaryTeal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 8.0,
                              end: 8.0,
                              bottom: 8.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    _quantity++;
                                    setState(() {});
                                    widget.onSelected(
                                      AddMealToCartParams(
                                        id: widget.id,
                                        quantity: _quantity,
                                        price: widget.price,
                                      ),
                                      true,
                                    );
                                  },
                                  child: SvgPicture.asset(
                                    'add'.toSvg,
                                    height: 24,
                                    width: 24,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '$_quantity',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                    fontSize:
                                    Dimensions.FONT_SIZE_EXTRA_LARGE,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: () {
                                    if (_quantity == 1) {
                                      _added = false;
                                      setState(() {});
                                      widget.onSelected(
                                        AddMealToCartParams(
                                          id: widget.id,
                                          quantity: 0,
                                          price: widget.price,
                                        ),
                                        false,
                                      );
                                      return;
                                    }
                                    _quantity--;
                                    setState(() {});
                                    widget.onSelected(
                                      AddMealToCartParams(
                                        id: widget.id,
                                        quantity: _quantity,
                                        price: widget.price,
                                      ),
                                      false,
                                    );
                                  },
                                  child: SvgPicture.asset(
                                    'minus'.toSvg,
                                    color: _quantity == 1
                                        ? null
                                        : ColorsManager.primaryTeal,
                                    height: 24,
                                    width: 24,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
