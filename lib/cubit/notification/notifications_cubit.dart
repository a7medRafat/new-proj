import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/notification_model.dart';
import 'package:jai/models/user_model.dart';

import 'notifications_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsCubit extends Cubit<NotificationsStates> {
  NotificationsCubit() : super(NotificationsInitState());

  final _api = DioHelper.instance;

  static NotificationsCubit get(context) => BlocProvider.of(context);

  List<NotificationModel>? notifications;
  bool unreadMessages = false;

  Future<void> getNotifications() async {
    emit(GetNotificationsLoadingState());
    final token = await UserModel.getToken;

    notifications = null;

    await _api
        .getData(
      ApiNames.getNotifications,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        notifications = [];
        final notificationsData = data['data']['notifications'];

        bool unreadMessages = false;
        notifications = notificationsData
            .map<NotificationModel>(
                (notification) => NotificationModel.fromJson(notification))
            .toList();

        unreadMessages =
            notificationsData.any((notification) => !notification['read']);
        this.unreadMessages = unreadMessages;
        emit(GetNotificationsSuccessState(unreadMessages: unreadMessages));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetNotificationsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetNotificationsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetNotificationsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetNotificationsErrorState('${data['message']}'));
        } else {
          emit(GetNotificationsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetNotificationsErrorState(e.toString()));
    });
  }

  void updateReadStatus(int id, bool isRead) {
    var index =
        notifications?.indexWhere((notification) => notification.id == id);
    if (index != null) {
      notifications?[index].read = isRead;
    }

    unreadMessages =
        notifications?.any((notification) => notification.read == false) ??
            false;

    emit(GetNotificationsSuccessState(unreadMessages: unreadMessages));
  }

  Future<void> deleteNotification(int id) async {
    emit(DeleteNotificationLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getNotifications}/$id',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        notifications?.removeWhere((notification) => notification.id == id);

        emit(DeleteNotificationSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(DeleteNotificationErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteNotificationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(DeleteNotificationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteNotificationErrorState('${data['message']}'));
        } else {
          emit(DeleteNotificationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(DeleteNotificationErrorState(e.toString()));
    });
  }

  Future<void> deleteNotifications() async {
    emit(DeleteNotificationLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.deleteNotification,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        notifications?.clear();

        emit(DeleteNotificationSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(DeleteNotificationErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(DeleteNotificationErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(DeleteNotificationErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(DeleteNotificationErrorState('${data['message']}'));
        } else {
          emit(DeleteNotificationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(DeleteNotificationErrorState(e.toString()));
    });
  }
}
