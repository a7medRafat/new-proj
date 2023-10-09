import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_restaurant_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class SuccessfullyOrderedScreen extends StatefulWidget {
  const SuccessfullyOrderedScreen({Key? key}) : super(key: key);

  @override
  State<SuccessfullyOrderedScreen> createState() =>
      _SuccessfullyOrderedScreenState();
}

class _SuccessfullyOrderedScreenState extends State<SuccessfullyOrderedScreen> {
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
            context,
            CupertinoPageRoute(builder: (_) => const NavScreen()),
            (route) => false);
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (builder) => const RateRestaurantBottomSheet(),
        );
        return true;
      },
      child: Scaffold(
        body: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.PADDING_SIZE_DEFAULT, vertical: 16),
            margin: const EdgeInsets.symmetric(
                horizontal: Dimensions.PADDING_SIZE_DEFAULT),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Theme.of(context).cardColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                100.h.ph,
                SvgPicture.asset('success'.toSvg),
                Text(
                  tr('ordered_successfully'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_OVER_LARGE,
                      fontWeight: FontWeight.w700),
                ),
                14.ph,
                Text(
                  tr('ordered_successfully_desc',
                      namedArgs: {'ordered_successfully_desc': '20'}),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                120.h.ph,
                CustomButton(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                        context,
                        CupertinoPageRoute(builder: (_) => const NavScreen()),
                        (route) => false);
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (builder) => const RateRestaurantBottomSheet(),
                    );
                  },
                  title: tr('back_to_main'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
