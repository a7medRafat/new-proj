import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/notification_model.dart';
import 'package:jai/models/user_model.dart';

import 'notifications_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class NotificationCubit extends Cubit<NotificationsStates> {
  NotificationCubit(this.notification) : super(NotificationsInitState());

  final _api = DioHelper.instance;

  static NotificationCubit get(context) => BlocProvider.of(context);

  NotificationModel notification;

  Future<bool> readNotification() async {
    emit(ReadNotificationsLoadingState());
    final token = await UserModel.getToken;
    var isRead = false;
    await _api
        .getData(
      '${ApiNames.readNotification}/${notification.id}',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        notification.read = true;

        isRead = true;
        emit(ReadNotificationsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(ReadNotificationsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(ReadNotificationsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(ReadNotificationsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(ReadNotificationsErrorState('${data['message']}'));
        } else {
          emit(ReadNotificationsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(ReadNotificationsErrorState(e.toString()));
    });
    return isRead;
  }
}
