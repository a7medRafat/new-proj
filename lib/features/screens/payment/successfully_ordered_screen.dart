import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/features/screens/nav/nav_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class SuccessfullyOrderedScreen extends StatefulWidget {
  const SuccessfullyOrderedScreen(
      {super.key, this.isReservation = false, this.members});
  final bool isReservation;
  final String? members;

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
            CupertinoPageRoute(
                builder: (_) => BlocProvider(
                      create: (context) => CartCubit(),
                      child: const NavScreen(),
                    )),
            (route) => false);
        // showModalBottomSheet(
        //   context: context,
        //   backgroundColor: Colors.transparent,
        //   isScrollControlled: true,
        //   builder: (builder) => const RateRestaurantBottomSheet(),
        // );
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
              children: [
                const Spacer(),
                SvgPicture.asset('success'.toSvg),
                Text(
                  tr(widget.isReservation
                      ? 'reserved_successfully'
                      : 'ordered_successfully'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_OVER_LARGE,
                      fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                if (widget.isReservation) ...{
                  const SizedBox(height: 14),
                  Text(
                    tr('table_reserved_successfully',
                        namedArgs: {'members': widget.members ?? ''}),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                },
                const Spacer(),
                CustomButton(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                        context,
                        CupertinoPageRoute(builder: (_) => const NavScreen()),
                        (route) => false);
                  },
                  title: tr('back_to_main'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
