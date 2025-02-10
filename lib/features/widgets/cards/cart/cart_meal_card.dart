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

class CartMealCard extends StatefulWidget {
  const CartMealCard(
      {super.key,
      required this.cartDetails,
      required this.onDelete,
      required this.onPressed});

  final CartDetails cartDetails;
  final Function(CartDetails) onDelete;
  final Function() onPressed;

  @override
  State<CartMealCard> createState() => _CartMealCardState();
}

class _CartMealCardState extends State<CartMealCard> {
  num _quantity = 1;
  Timer? _debounce;

  _updateItem() async {
    CartCubit cubit = context.read<CartCubit>();
    // if (_debounce?.isActive ?? false) _debounce?.cancel();
    // _debounce = Timer(const Duration(milliseconds: 700), () async {
    await cubit.updateCartItem(
        itemId: widget.cartDetails.id!, quantity: _quantity);
    // });
  }

  num _getMealPrice() {
    return (widget.cartDetails.price ?? 0) / (widget.cartDetails.quantity ?? 1);
  }

  @override
  Widget build(BuildContext context) {
    _quantity = widget.cartDetails.quantity ?? 1;
    return Slidable(
      key: ValueKey(widget.cartDetails.id.toString()),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        children: [
          // SlidableAction(
          //   onPressed: (_) async {
          //     if (await Vibration.hasVibrator()) {
          //       Vibration.vibrate(duration: 100);
          //     }
          //     widget.onDelete(widget.cartDetails.id!);
          //   },
          //   label: tr('delete'),
          //   icon: Icons.delete_outlined,
          //   backgroundColor: Theme.of(context).colorScheme.secondary,
          //   foregroundColor: ColorsManager.whiteColor,
          // ),
          Expanded(
            child: InkWell(
              onTap: () async {
                if (await Vibration.hasVibrator()) {
                  Vibration.vibrate(duration: 100);
                }
                widget.onDelete(widget.cartDetails);
                Slidable.of(context)?.close();
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'delete'.toSvg,
                      color: Theme.of(context).cardColor,
                    ),
                    const SizedBox(height: 6),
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
      child: BlocConsumer<CartCubit, CartState>(
        listener: (context, state) async {
          if (state.isError) {
            showCustomSnackBar(
                state.errorMessage ?? tr('server_error'), context,
                isError: true, isToast: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
        },
        builder: (context, state) {
          return Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              InkWell(
                onTap: widget.onPressed,
                child: Container(
                  margin: EdgeInsetsDirectional.fromSTEB(32, 0, 0, 8),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context)
                            .shadowColor
                            .withValues(alpha: 0.02),
                        offset: const Offset(0, 0),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SizedBox(
                            width: 64,
                          ),
                          Expanded(
                            child: Text(
                              '${widget.cartDetails.meal?.name ?? ' '} ${widget.cartDetails.sizeId != 0 && widget.cartDetails.size != null ? '(${widget.cartDetails.size ?? ''})' : ''} \n(${_getMealPrice()} ${tr('rs')})',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                      fontWeight: FontWeight.w400),
                              // overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () {
                                  _quantity++;
                                  setState(() {});
                                  _updateItem();
                                },
                                icon: SvgPicture.asset('add'.toSvg),
                              ),
                              Text(
                                '$_quantity',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                        fontSize:
                                            Dimensions.FONT_SIZE_EXTRA_LARGE,
                                        fontWeight: FontWeight.w700),
                              ),
                              IconButton(
                                onPressed: () async {
                                  if (_quantity > 1) {
                                    setState(() => _quantity--);
                                    _updateItem();
                                  } else {
                                    Slidable.of(context)?.openEndActionPane();
                                    await Future.delayed(
                                        const Duration(milliseconds: 300));
                                    widget.onDelete(widget.cartDetails);
                                    Slidable.of(context)?.close();
                                  }
                                },
                                icon: SvgPicture.asset(
                                  'minus'.toSvg,
                                  color: ColorsManager.primaryTeal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      ...?widget.cartDetails.extras?.map(
                        (extra) => Padding(
                          padding: EdgeInsets.symmetric(horizontal: 64.w),
                          child: Text(
                            '${extra.name ?? ''} (${extra.quantity ?? 0})',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (isNotBlank(widget.cartDetails.notes))
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 64.w),
                          child: Text(
                            widget.cartDetails.notes ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              CachedNetworkImage(
                imageUrl: widget.cartDetails.meal?.imagePath ?? '',
                width: 78.w,
                height: 78.h,
                fit: BoxFit.cover,
                imageBuilder: (context, imageProvider) => CircleAvatar(
                  radius: 56,
                  backgroundColor: ColorsManager.scaffoldBackgroundColor,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                placeholder: (context, url) =>
                    const CupertinoActivityIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ],
          );
        },
      ),
    );
  }
}
