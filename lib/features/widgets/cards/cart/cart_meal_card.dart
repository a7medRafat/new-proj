import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:quiver/strings.dart';
import 'package:vibration/vibration.dart';
// ... باقي الـ imports بدون تغيير ...

class CartMealCard extends StatefulWidget {
  const CartMealCard({
    super.key,
    required this.cartDetails,
    required this.onDelete,
    required this.onPressed,
  });

  final CartDetails cartDetails;
  final Function(CartDetails) onDelete;
  final Function() onPressed;

  @override
  State<CartMealCard> createState() => _CartMealCardState();
}

class _CartMealCardState extends State<CartMealCard> with SingleTickerProviderStateMixin {
  num _quantity = 1;

  late SlidableController _slidableController;

  @override
  void initState() {
    super.initState();
    _quantity = widget.cartDetails.quantity ?? 1;
    _slidableController = SlidableController(this);
  }

  @override
  void dispose() {
    _slidableController.dispose();
    super.dispose();
  }

  Future<void> _updateItem() async {
    final cubit = context.read<CartCubit>();
    await cubit.updateCartItem(
      itemId: widget.cartDetails.id!,
      quantity: _quantity,
    );
  }

  num _getMealPrice() {
    return (widget.cartDetails.price ?? 0) / (widget.cartDetails.quantity ?? 1);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) async {
        if (state.isError) {
          showCustomSnackBar(
            state.errorMessage ?? tr('server_error'),
            context,
            isError: true,
            isToast: true,
          );
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        }
      },
      builder: (context, state) {
        return Slidable(
          key: ValueKey(widget.cartDetails.id.toString()),
          controller: _slidableController,
          endActionPane: ActionPane(
            motion: const BehindMotion(),
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    if (await Vibration.hasVibrator()) {
                      Vibration.vibrate(duration: 100);
                    }
                    widget.onDelete(widget.cartDetails);
                    _slidableController.close();
                  },
                  child: Container(
                    margin: EdgeInsets.only(bottom: 4.h),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          'delete'.toSvg,
                          color: Theme.of(context).cardColor,
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          tr('delete'),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          child: InkWell(
            onTap: widget.onPressed,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.02),
                    offset: const Offset(0, 0),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.cartDetails.meal?.imagePath ?? '',
                    width: 70.w,
                    height: 70.h,
                    fit: BoxFit.cover,
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 40.r,
                      backgroundColor: ColorsManager.scaffoldBackgroundColor,
                      child: Container(
                        margin: EdgeInsets.all(4.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    placeholder: (context, url) => const CupertinoActivityIndicator(),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.cartDetails.meal?.name ?? ''}'
                          '${(widget.cartDetails.sizeId != 0 && widget.cartDetails.size != null) ? ' (${widget.cartDetails.size})' : ''} '
                          '\n(${_getMealPrice()} ${tr('rs')})',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                fontWeight: FontWeight.w400,
                              ),
                        ),
                        SizedBox(height: 4.h),
                        if (widget.cartDetails.extras?.isNotEmpty ?? false)
                          ...widget.cartDetails.extras!.map(
                            (extra) => Text(
                              '${extra.name ?? ''} (${extra.quantity ?? 0})',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400,
                                  ),
                            ),
                          ),
                        if (isNotBlank(widget.cartDetails.notes))
                          Text(
                            widget.cartDetails.notes ?? '',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_SMALL,
                                  fontWeight: FontWeight.w700,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            maxLines: 1,
                          ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() => _quantity++);
                          _updateItem();
                        },
                        icon: SvgPicture.asset('add'.toSvg),
                      ),
                      Text(
                        '$_quantity',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      IconButton(
                        onPressed: () async {
                          if (_quantity > 1) {
                            setState(() => _quantity--);
                            _updateItem();
                          } else {
                            widget.onDelete(widget.cartDetails);
                          }
                        },
                        icon: SvgPicture.asset(
                          'minus'.toSvg,
                          colorFilter: const ColorFilter.mode(
                            ColorsManager.primaryTeal,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
