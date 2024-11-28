import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/notification/notification_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/notifications/notificaiton_sheet.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/notifications/notification_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/confirm_cancel_popup.dart';
import 'package:jai/models/notification_model.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    final NotificationsCubit cubit = NotificationsCubit.get(context);
    cubit.getNotifications();
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsCubit, NotificationsStates>(
      listener: (context, state) {
        if (state is GetNotificationsErrorState) {
          showCustomSnackBar(state.message, context);
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
      },
      builder: (context, state) {
        final cubit = NotificationsCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: Text(
              tr('notifications'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                  fontWeight: FontWeight.w700),
            ),
            leading: const Back(),
            actions: [
              if (cubit.notifications?.isNotEmpty ?? false)
                IconButton(
                  onPressed: () {
                    showDialog(
                        context: context,
                        builder: (_) => ConfirmCancelPopUp(
                              title: tr('sure_delete_notifications'),
                              onConfirm: () {
                                NotificationsCubit.get(context)
                                    .deleteNotifications();
                                if (!mounted) return;
                                Navigator.pop(context);
                              },
                            ));
                  },
                  icon: SvgPicture.asset('delete'.toSvg),
                ),
            ],
            elevation: 0,
          ),
          body: state is GetNotificationsLoadingState ||
                  state is DeleteNotificationLoadingState
              ? AppProgressBar()
              : cubit.notifications?.isEmpty ?? true
                  ? SmartRefresher(
                      enablePullDown: true,
                      enablePullUp: false,
                      header: WaterDropHeader(
                        complete: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const Icon(
                              Icons.done,
                              color: Colors.grey,
                            ),
                            15.pw,
                            Text(
                              tr('refresh_completed'),
                              style: const TextStyle(color: Colors.grey),
                            )
                          ],
                        ),
                      ),
                      controller: _refreshController,
                      onRefresh: _getData,
                      child: EmptyWidget(
                        title: tr('notifications_empty'),
                        assetPath: 'notification_empty'.toSvg,
                      ),
                    )
                  : SlidableAutoCloseBehavior(
                      child: SmartRefresher(
                        enablePullDown: true,
                        enablePullUp: false,
                        header: WaterDropHeader(
                          complete: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.done,
                                color: Colors.grey,
                              ),
                              15.pw,
                              Text(
                                tr('refresh_completed'),
                                style: const TextStyle(color: Colors.grey),
                              )
                            ],
                          ),
                        ),
                        controller: _refreshController,
                        onRefresh: _getData,
                        child: ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 16),
                          children: cubit.notifications
                                  ?.map(
                                    (notification) =>
                                        BlocProvider<NotificationCubit>(
                                      create: (_) =>
                                          NotificationCubit(notification),
                                      child: NotificationCard(
                                        key: ValueKey(notification.id),
                                        openPopUp: () {
                                          showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            isScrollControlled: true,
                                            useSafeArea: true,
                                            builder: (builder) =>
                                                NotificationSheet(
                                              notification: notification,
                                            ),
                                          );
                                        },
                                        onDelete: cubit.deleteNotification,
                                      ),
                                    ),
                                  )
                                  .toList() ??
                              [],
                        ),
                      ),
                    ),
        );
      },
    );
  }

  void _showPopupDialog(BuildContext context, NotificationModel notification) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9B9B3).withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SvgPicture.asset(
                          'red_notification'.toSvg,
                          height: 12,
                          width: 12,
                        ),
                      ),
                    ),
                    8.pw,
                    Text(tr('notification_details'),
                        style:
                            Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ))
                  ]),
                  Close(),
                ],
              ),
              const Divider(),
              24.ph,
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      notification.title ?? '',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_LARGE,
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    12.ph,
                    Text(notification.body ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w400,
                            ),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
              24.ph,
            ],
          ),
        );
      },
    );
  }
}
