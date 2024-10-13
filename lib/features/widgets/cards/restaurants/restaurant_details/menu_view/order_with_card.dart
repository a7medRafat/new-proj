import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/models/add_meal_to_cart_params.dart';

class OrderTogetherCard extends StatefulWidget {
  const OrderTogetherCard(
      {super.key,
      required this.id,
      required this.title,
      required this.price,
      required this.onSelected,
      required this.imagePath});

  final String imagePath;
  final String title;
  final int id;
  final num price;
  final Function(AddMealToCartParams) onSelected;

  @override
  State<OrderTogetherCard> createState() => _OrderTogetherCardState();
}

class _OrderTogetherCardState extends State<OrderTogetherCard> {
  bool _added = false;
  int _quantity = 1;
  Timer? timer;

  @override
  void dispose() {
    super.dispose();
    timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 120,
            width: 140,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).primaryColor.withOpacity(0.04),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.02),
              ),
              // shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: CachedNetworkImage(
              imageUrl: widget.imagePath,
              width: 60.w,
              height: 95.h,
              fit: BoxFit.cover,
              progressIndicatorBuilder: (context, url, downloadProgress) =>
                  Center(
                      child: SizedBox(
                          height: 20.0, width: 40, child: AppProgressBar())),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          8.ph,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                  ),
                ),
                4.pw,
                Expanded(
                  child: Text(
                    '${widget.price} ${tr('rs')}',
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
          10.ph,
          if (!_added)
            InkWell(
              onTap: () {
                _added = true;
                setState(() {});
                widget.onSelected(AddMealToCartParams(
                  id: widget.id,
                  quantity: _quantity,
                  price: widget.price,
                ));
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 2, horizontal: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  tr('add'),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w700),
                ),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    _quantity++;
                    setState(() {});
                    widget.onSelected(AddMealToCartParams(
                      id: widget.id,
                      quantity: _quantity,
                      price: widget.price,
                    ));
                  },
                  // onLongPress: () {
                  //   timer = Timer.periodic(const Duration(milliseconds: 50),
                  //       (timer) {
                  //     _quantity++;
                  //     setState(() {});
                  //     widget.onSelected(AddMealToCartParams(
                  //       id: widget.id,
                  //       quantity: _quantity,
                  //     ));
                  //   });
                  //   setState(() {});
                  // },
                  // onLongPressEnd: (_) {
                  //   timer?.cancel();
                  //   setState(() {});
                  // },
                  child: SvgPicture.asset(
                    'add'.toSvg,
                    height: 24,
                    width: 24,
                  ),
                ),
                10.pw,
                Text(
                  '$_quantity',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      fontWeight: FontWeight.w700),
                ),
                10.pw,
                GestureDetector(
                  onTap: () {
                    if (_quantity == 1) {
                      _added = false;
                      setState(() {});
                      widget.onSelected(AddMealToCartParams(
                        id: widget.id,
                        quantity: 0,
                        price: widget.price,
                      ));
                      return;
                    }
                    _quantity--;
                    setState(() {});
                    widget.onSelected(AddMealToCartParams(
                      id: widget.id,
                      quantity: _quantity,
                      price: widget.price,
                    ));
                  },
                  // onLongPress: () {
                  //   timer = Timer.periodic(const Duration(milliseconds: 50),
                  //       (timer) {
                  //     if (_quantity == 1) {
                  //       _added = false;
                  //       this.timer?.cancel();
                  //       setState(() {});
                  //       return;
                  //     }
                  //     _quantity--;
                  //     setState(() {});
                  //   });
                  //   setState(() {});
                  // },
                  // onLongPressEnd: (_) {
                  //   timer?.cancel();
                  //   setState(() {});
                  // },
                  child: SvgPicture.asset(
                    'minus'.toSvg,
                    color: _quantity == 1
                        ? null
                        : Theme.of(context).colorScheme.secondary,
                    height: 24,
                    width: 24,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
