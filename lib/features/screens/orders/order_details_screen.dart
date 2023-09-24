import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/orders/order_details/car_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/meal_details_card.dart';
import 'package:jai/features/widgets/cards/orders/order_details/order_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/price_details_widget.dart';
import 'package:jai/features/widgets/cards/tables/table_details/status_card.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/pop_ups/change_status_popup.dart';
import 'package:jai/features/widgets/pop_ups/confirm_delivered_popup.dart';
import 'package:share_plus/share_plus.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          tr('details'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MealDetailsCard(),
              10.ph,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: status == 'canceled' ||
                              status == 'delivered' ||
                              status == 'done'
                          ? null
                          : () => showDialog(
                              context: context,
                              builder: (_) => ChangeStatusPopUp(
                                    selectedOption: status,
                                    options: const [
                                      'pending',
                                      'processing',
                                      'ready',
                                      'delivered',
                                      'cancel',
                                    ],
                                  )),
                      child: StatusCard(status: status)),
                  IconButton(
                    onPressed: () => Share.share(
                        'Hello, Here Is Invoice Details https://kabret.com'),
                    icon: Icon(
                        Platform.isAndroid ? Icons.share : Icons.ios_share,
                        color: Theme.of(context).primaryColor),
                  ),
                ],
              ),
              24.ph,
              const OrderDetailsWidget(),
              24.ph,
              const CarDetailsWidget(),
              24.ph,
              const PriceDetailsWidget(),
              if (status == 'ready') ...{
                36.ph,
                CustomButton(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => const ConfirmDeliveredPopUp(),
                  ),
                  title: tr('confirm_delivery'),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
