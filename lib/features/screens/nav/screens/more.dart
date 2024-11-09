import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/auth/auth_states.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/favourite_destinations_screen.dart';
import 'package:jai/features/screens/more/change_name_or_phone/edit_data_screen.dart';
import 'package:jai/features/screens/more/faqs/faqs_screen.dart';
import 'package:jai/features/screens/more/favourites/favourites_screen.dart';
import 'package:jai/features/screens/more/my_cars/my_cars_screen.dart';
import 'package:jai/features/screens/more/terms_conditions/terms_conditions_screen.dart';
import 'package:jai/features/screens/nav/screens/my_orders_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/change_language_bottom_sheet.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_app_bottom_sheet.dart';
import 'package:jai/features/widgets/cards/more/more_card.dart';
import 'package:jai/features/widgets/cards/more/more_circle_card.dart';
import 'package:jai/features/widgets/cards/more/more_group_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/pop_ups/confirm_cancel_popup.dart';
import 'package:jai/features/widgets/pop_ups/confirm_popup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  void initState() {
    super.initState();
    isDeleteUserBtnEnable();
  }

  Future<void> isDeleteUserBtnEnable() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    isDeleteUserBtnActive =
        sharedPreferences.getBool(AppConstants.deleteUserBtnKey) ?? false;
  }

  bool? isDeleteUserBtnActive = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthStates>(
      listener: (context, state) {
        if (state is LogoutLoadingState) {
          Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                builder: (_) => const LoginScreen(),
              ),
              (route) => false);
        }
        if (state is DeleteAccountSuccessState) {
          showCustomSnackBar(state.message, context, isError: false);
          Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                builder: (_) => const LoginScreen(),
              ),
              (route) => false);
        } else if (state is DeleteAccountErrorState) {
          showCustomSnackBar(state.error, context, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = AuthCubit.get(context);
        // final NotificationsCubit notificationsCubit =
        //     NotificationsCubit.get(context);
        return Stack(
          children: [
            Image.asset(
              'more_top'.toPng,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsetsDirectional.only(
                    start: 16, end: 16, top: 24, bottom: 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => const EditDataScreen(),
                              )),
                          child: Row(
                            children: [
                              Container(
                                height: 70,
                                width: 70,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).dividerTheme.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Theme.of(context)
                                          .scaffoldBackgroundColor,
                                      width: 8),
                                ),
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  'user'.toSvg,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              16.pw,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${tr('welcome')} ${cubit.currentUser?.name?.split(' ').firstOrNull}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                  10.ph,
                                  Text(
                                    '+${cubit.currentUser?.phone}',
                                    textDirection: TextDirection.ltr,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w400),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // InkWell(
                        //     onTap: () => Navigator.push(
                        //         context,
                        //         CupertinoPageRoute(
                        //             builder: (_) => const NotificationsScreen())),
                        //     child: SvgPicture.asset(
                        //         (notificationsCubit.unreadMessages
                        //                 ? 'notifications_more'
                        //                 : 'bell-notification-more')
                        //             .toSvg)),
                      ],
                    ),
                    27.ph,
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          MoreCircleCard(
                            onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const FavouritesScreen(),
                                )),
                            assetPath: 'more_fav',
                            title: 'favourites',
                          ),
                          MoreCircleCard(
                            onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const MyOrdersScreen(),
                                )),
                            assetPath: 'more_orders',
                            title: 'my_orders',
                          ),
                          MoreCircleCard(
                            onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) => const MyCarsScreen(),
                                )),
                            assetPath: 'more_cars',
                            title: 'my_cars',
                          ),
                          // SettingsCircleCard(
                          //   onTap: () {},
                          //   // onTap: () => Navigator.push(
                          //   //     context,
                          //   //     CupertinoPageRoute(
                          //   //         builder: (_) => const MyReservationsScreen())),
                          //   assetPath: 'more_gift',
                          //   title: 'gifts',
                          // ),
                        ],
                      ),
                    ),
                    16.ph,
                    MoreGroupWidget(
                      title: 'settings',
                      assetPath: 'settings',
                      cards: [
                        MoreCard(
                          onTap: () => Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => const EditDataScreen(),
                              )),
                          title: 'edit_profile',
                        ),
                        MoreCard(
                          onTap: () async {
                            final location = await Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (_) =>
                                        const FavouriteDestinationsScreen()));

                            if (!mounted) return;

                            context.read<LocationCubit>().selectedLocation =
                                location;
                          },
                          title: 'location',
                        ),
                        MoreCard(
                          onTap: () => showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (builder) =>
                                const ChangeLanguageBottomSheet(),
                          ),
                          title: 'change_language',
                          isLast: true,
                        ),
                      ],
                    ),
                    16.ph,
                    state is DeleteAccountLoadingState
                        ? Center(
                            child: AppProgressBar(),
                          )
                        : BlocBuilder<GeneralCubit, GeneralStates>(
                            builder: (context, state) {
                              // Access the settings from the state if loaded, or set default if not available

                              return MoreGroupWidget(
                                title: 'help',
                                assetPath: 'help',
                                cards: [
                                  MoreCard(
                                    onTap: () => Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                        builder: (_) => const FaqsScreen(),
                                      ),
                                    ),
                                    title: 'faqs',
                                  ),
                                  MoreCard(
                                    onTap: () => Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                        builder: (_) =>
                                            const TermsConditionsScreen(),
                                      ),
                                    ),
                                    title: 'terms_conditions',
                                  ),
                                  MoreCard(
                                    onTap: () => showModalBottomSheet(
                                      context: context,
                                      backgroundColor: Colors.transparent,
                                      isScrollControlled: true,
                                      builder: (builder) =>
                                          const RateAppBottomSheet(),
                                    ),
                                    title: 'rate_app',
                                    isLast: !isDeleteUserBtnActive! == true,
                                  ),
                                  if (isDeleteUserBtnActive == true)
                                    MoreCard(
                                      onTap: () async {
                                        if (await Vibration.hasVibrator() ??
                                            false) {
                                          Vibration.vibrate(duration: 100);
                                        }
                                        if (!mounted) return;
                                        showDialog(
                                          context: context,
                                          builder: (_) => ConfirmPopUp(
                                            title: tr('sure_delete'),
                                            onConfirm: () {
                                              Navigator.pop(context);
                                              cubit.deleteAccount();
                                            },
                                          ),
                                        );
                                      },
                                      title: 'delete_account',
                                      isRed: true,
                                      withoutIcon: true,
                                      isLast: true,
                                    ),
                                ],
                              );
                            },
                          ),
                    16.ph,
                    if (state is! DeleteAccountLoadingState)
                      MoreGroupWidget(
                        cards: [
                          MoreCard(
                            onTap: () => {
                              showDialog(
                                  context: context,
                                  builder: (_) => ConfirmCancelPopUp(
                                        title: tr('sure_logout'),
                                        onConfirm: cubit.logout,
                                        onCancel: () {},
                                      ))
                            },
                            title: 'logout',
                            assetPath: 'logout',
                            isLast: true,
                          ),
                        ],
                      ),
                    100.ph
                  ],
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
