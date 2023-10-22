import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:vibration/vibration.dart';

class CartMealCard extends StatefulWidget {
  const CartMealCard(
      {super.key, this.onTap, required this.index, required this.onDelete});

  final VoidCallback? onTap;
  final int index;
  final Function(int) onDelete;

  @override
  State<CartMealCard> createState() => _CartMealCardState();
}

class _CartMealCardState extends State<CartMealCard> {
  num _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(widget.index.toString()),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                if (await Vibration.hasVibrator() ?? false) {
                  Vibration.vibrate(duration: 100);
                }
                widget.onDelete(widget.index);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(10),
                  // borderRadius: BorderRadius.horizontal(
                  //   left: context.locale.languageCode == 'ar'
                  //       ? const Radius.circular(10)
                  //       : const Radius.circular(0),
                  //   right: context.locale.languageCode == 'en'
                  //       ? const Radius.circular(10)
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
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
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
      child: Stack(
        alignment: context.locale.languageCode == 'ar'
            ? Alignment.centerRight
            : Alignment.centerLeft,
        children: [
          Container(
            margin: EdgeInsets.only(
              right: context.locale.languageCode == 'ar' ? 32 : 0,
              left: context.locale.languageCode == 'en' ? 32 : 0,
              bottom: 8,
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              // borderRadius: BorderRadius.only(
              //   topRight: Radius.circular(
              //       context.locale.languageCode == 'ar' ? 10 : 0),
              //   topLeft: Radius.circular(
              //       context.locale.languageCode == 'en' ? 10 : 0),
              //   bottomRight: Radius.circular(
              //       context.locale.languageCode == 'ar' ? 10 : 0),
              //   bottomLeft: Radius.circular(
              //       context.locale.languageCode == 'en' ? 10 : 0),
              // ),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.02),
                  offset: const Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              children: [
                64.pw,
                Expanded(
                  child: Text(
                    'لوريم إيبسوم نص شكلي',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                8.pw,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        _quantity++;
                        setState(() {});
                      },
                      icon: SvgPicture.asset('add'.toSvg),
                    ),
                    Text(
                      '$_quantity',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                          fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () {
                        if (_quantity == 1) return;
                        _quantity--;
                        setState(() {});
                      },
                      icon: SvgPicture.asset('minus'.toSvg),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 68,
            width: 68,
            child: CircleAvatar(
              radius: 56,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.all(8), // Border radius
                child: ClipOval(
                  child: Image.asset(
                    'food'.toImage,
                    height: 68,
                    width: 68,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
