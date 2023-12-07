import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/features/screens/more/my_reservations/reservation_details_screen.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';

class ReservationCard extends StatelessWidget {
  const ReservationCard(
      {super.key, required this.statusBackgroundColor, this.statusTextStyle});

  final TextStyle? statusTextStyle;
  final Color statusBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final cubit = ReservationCubit.get(context);
    final reservation = cubit.reservation;
    return InkWell(
      onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => BlocProvider<ReservationCubit>.value(
                  value: cubit, child: const ReservationDetailsScreen()))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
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
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CachedNetworkImage(
                    imageUrl: reservation.branch?.logo ?? '',
                    width: 70.w,
                    height: 70.h,
                    fit: BoxFit.cover,
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 56,
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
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
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) =>
                            const CupertinoActivityIndicator(),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                  // Image.asset(
                  //   'restaurant_circle'.toImage,
                  //   fit: BoxFit.cover,
                  // ),
                  12.pw,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text(
                        //   '${tr('table')} ${reservation.tableId}',
                        //   style: Theme.of(context)
                        //       .textTheme
                        //       .labelLarge
                        //       ?.copyWith(
                        //           fontSize: Dimensions.FONT_SIZE_SMALL,
                        //           fontWeight: FontWeight.w400),
                        //   overflow: TextOverflow.ellipsis,
                        // ),
                        // 4.ph,
                        Text(
                          '${tr('reservation_number')}: #${reservation.id}',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                        4.ph,
                        Text(
                          '${tr('members_count')}: ${reservation.membersCount}',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                        4.ph,
                        Text(
                          reservation.date ?? '',
                          // '06/11/2023 9.00 ${tr('am')}',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            8.pw,
            StatusCard(
              title: reservation.status ?? '',
              textStyle: statusTextStyle,
              color: statusBackgroundColor,
            ),
          ],
        ),
      ),
    );
  }
}
