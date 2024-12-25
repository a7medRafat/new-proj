import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/notification_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'notifications_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit()
      : super(NotificationsState(status: NotificationsStatus.initial));

  final _api = DioHelper.instance;

  static NotificationsCubit get(context) => BlocProvider.of(context);

  // List<NotificationModel>? notifications;

  final logger = Logger();

  Future<void> getNotifications() async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.getNotifications,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        List<NotificationModel> notifications = [];
        final notificationsData = data['data']['notifications'];

        bool unreadMessages = false;
        notifications = notificationsData
            .map<NotificationModel>(
                (notification) => NotificationModel.fromJson(notification))
            .toList();

        unreadMessages =
            notificationsData.any((notification) => !notification['read']);

        emit(state.copyWith(
            status: NotificationsStatus.loaded,
            unreadMessages: unreadMessages,
            notifications: notifications));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(NotificationsState(
            status: NotificationsStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(NotificationsState(
        status: NotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    });
  }

  Future<void> deleteNotification(int? id) async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getNotifications}/$id',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        var newNotifications = [...state.notifications!];
        newNotifications.removeWhere((notification) => notification.id == id);

        emit(state.copyWith(
            status: NotificationsStatus.loaded,
            notifications: newNotifications));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(NotificationsState(
            status: NotificationsStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(NotificationsState(
        status: NotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    });
  }

  Future<void> deleteNotifications() async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.deleteNotification,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(NotificationsState(
            status: NotificationsStatus.loaded,
            unreadMessages: false,
            notifications: []));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(NotificationsState(
            status: NotificationsStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(NotificationsState(
        status: NotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    });
  }

  Future<void> readNotification(int? notificationId) async {
    // emit(state.copyWith(status: NotificationsStatus.loading));
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.readNotification}/$notificationId',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        var index = state.notifications
            ?.indexWhere((notification) => notification.id == notificationId);
        var newNotifications = [...state.notifications!];
        if (index != null) {
          newNotifications[index].read = true;
        }
        bool unreadMessages = newNotifications
            .any((notification) => !(notification.read == true));
        emit(state.copyWith(
            status: NotificationsStatus.loaded,
            notifications: newNotifications,
            unreadMessages: unreadMessages));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(state.copyWith(
            status: NotificationsStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(state.copyWith(
        status: NotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    });
  }
}
