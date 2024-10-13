import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/models/coupon_model.dart';

class CartPriceDetailsWidget extends StatelessWidget {
  const CartPriceDetailsWidget({super.key, this.coupon});
  final CouponModel? coupon;

  _calculateTaxAmount(BuildContext context) {
    final cart = CartCubit.get(context).cart;

    return ((cart?.paymentSummary?.tax ?? 0) / 100) * (cart?.amount ?? 0);
  }

  _calculateAmount(BuildContext context) {
    final cart = CartCubit.get(context).cart;

    return ((cart?.amount ?? 0) - (cart?.discountAmount ?? 0));
  }

  _calculateTotalAmount(BuildContext context) {
    return _calculateAmount(context) + _calculateTaxAmount(context);
  }

  _calculateCouponAmount(BuildContext context) {
    final cart = CartCubit.get(context).cart;
    if (coupon?.couponType?.id == 1) {
      return (cart?.amount ?? 0) * ((coupon?.value ?? 0) / 100);
    }
    return coupon?.value ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartCubit.get(context).cart;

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
          data: '${cart?.paymentSummary?.price ?? 0} ${tr('rs')}',
        ),
        DetailsRow(
          title: tr('extras'),
          data: '${cart?.paymentSummary?.extras ?? 0} ${tr('rs')}',
        ),
        if (cart?.paymentSummary?.discount != 0 &&
            cart?.paymentSummary?.discount != null)
          DetailsRow(
            title: tr('discounts'),
            data:
                '- ${(cart?.paymentSummary?.discount ?? 0).toStringAsFixed(2)} ${tr('rs')}',
            isSecondaryColor: true,
          ),
        DetailsRow(
          title: tr('tax'),
          data:
              '${_calculateTaxAmount(context).toStringAsFixed(2)} ${tr('rs')}',
        ),
        const Divider(),
        DetailsRow(
          title: tr('total'),
          data:
              '${_calculateTotalAmount(context).toStringAsFixed(2)} ${tr('rs')}',
          isSecondaryColor: false,
          withBackground: true,
        ),
      ],
    );
  }
}
