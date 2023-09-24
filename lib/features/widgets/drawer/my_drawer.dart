import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/orders/orders_screen.dart';
import 'package:jai/features/screens/tables/tables_screen.dart';
import 'package:jai/features/widgets/drawer/drawer_card.dart';
import 'package:jai/features/widgets/pop_ups/change_language_popup.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 3 / 4,
          margin: EdgeInsets.symmetric(vertical: 70.h),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.horizontal(
              left: context.locale.languageCode == 'ar'
                  ? const Radius.circular(30)
                  : Radius.zero,
              right: context.locale.languageCode == 'en'
                  ? const Radius.circular(30)
                  : Radius.zero,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.only(
                    topLeft: context.locale.languageCode == 'ar'
                        ? const Radius.circular(30)
                        : Radius.zero,
                    topRight: context.locale.languageCode == 'en'
                        ? const Radius.circular(30)
                        : Radius.zero,
                  ),
                ),
                child: Column(
                  children: [
                    50.h.ph,
                    Text(
                      '${tr('welcome')} لوريم',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          fontWeight: FontWeight.w400),
                    ),
                    25.ph,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          tr('busy'),
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  fontWeight: FontWeight.w400),
                        ),
                        16.pw,
                        CupertinoSwitch(
                            value: _busy,
                            activeColor: Theme.of(context).primaryColor,
                            onChanged: (busy) {
                              _busy = busy;
                              setState(() {});
                            }),
                      ],
                    ),
                    16.ph,
                  ],
                ),
              ),
              14.ph,
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  children: [
                    DrawerCard(
                      onTap: () => Navigator.pushReplacement(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const OrdersScreen(),
                        ),
                      ),
                      assetPath: 'orders',
                      title: tr('orders'),
                    ),
                    Divider(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                    ),
                    DrawerCard(
                      onTap: () => Navigator.pushReplacement(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const TablesScreen(),
                        ),
                      ),
                      assetPath: 'tables',
                      title: tr('tables'),
                    ),
                    Divider(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                    ),
                    DrawerCard(
                      onTap: () => showDialog(
                          context: context,
                          builder: (_) => const ChangeLanguagePopUp()),
                      assetPath: 'language',
                      title: context.locale.languageCode == 'ar'
                          ? 'العربية'
                          : 'English',
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: DrawerCard(
                  onTap: () => Navigator.pushAndRemoveUntil(
                      context,
                      CupertinoPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false),
                  assetPath: 'logout',
                  title: tr('logout'),
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 70,
          width: 70,
          margin: EdgeInsets.only(top: 35.h),
          decoration: BoxDecoration(
            color: Theme.of(context).dividerColor,
            shape: BoxShape.circle,
            border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor, width: 8),
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset('user'.toSvg),
        ),
      ],
    );
  }
}
