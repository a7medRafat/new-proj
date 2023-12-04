import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/models/cart_model.dart';
import 'package:jai/models/coupon_model.dart';

class CartPriceDetailsWidget extends StatelessWidget {
  const CartPriceDetailsWidget({super.key, required this.cart, this.coupon});

  final CartModel cart;
  final CouponModel? coupon;

  _calculateTotal() {
    if (coupon?.couponType?.id == 1) {
      return (cart.amount ?? 0) -
          ((cart.amount ?? 0) * ((coupon?.value ?? 0) / 100));
    }
    return (cart.amount ?? 0) - (coupon?.value ?? 0);
  }

  _calculateCouponAmount() {
    if (coupon?.couponType?.id == 1) {
      return (cart.amount ?? 0) * ((coupon?.value ?? 0) / 100);
    }
    return coupon?.value ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('payment_summary'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        6.ph,
        DetailsRow(
          title: tr('product_price'),
          data: '${cart.amount} ${tr('rs')}',
        ),
        DetailsRow(
          title: tr('discounts'),
          data: '- ${_calculateCouponAmount()} ${tr('rs')}',
          isGreenColor: true,
        ),
        DetailsRow(
          title: tr('extras'),
          data: '0.0 ${tr('rs')}',
        ),

        /// TODO: Tax add when come from api
        // DetailsRow(
        //   title: tr('tax'),
        //   data: '0.0 ${tr('rs')}',
        // ),
        const Divider(),
        DetailsRow(
          title: tr('total'),
          data: '${_calculateTotal()} ${tr('rs')}',
          isSecondaryColor: true,
          withBackground: true,
        ),
      ],
    );
  }
}
