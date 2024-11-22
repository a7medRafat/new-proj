abstract class NotificationsStates {}

class NotificationsInitState extends NotificationsStates {}

class GetNotificationsSuccessState extends NotificationsStates {
  GetNotificationsSuccessState({required this.unreadMessages});
  bool unreadMessages;
}

class GetNotificationsErrorState extends NotificationsStates {
  GetNotificationsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class GetNotificationsLoadingState extends NotificationsStates {}

class ReadNotificationsSuccessState extends NotificationsStates {
  ReadNotificationsSuccessState({required this.message});
  String message;
}

class ReadNotificationsErrorState extends NotificationsStates {
  ReadNotificationsErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class ReadNotificationsLoadingState extends NotificationsStates {}

class DeleteNotificationSuccessState extends NotificationsStates {
  DeleteNotificationSuccessState({required this.message});
  String message;
}

class DeleteNotificationErrorState extends NotificationsStates {
  DeleteNotificationErrorState(this.message, {this.statusCode});
  String message;
  int? statusCode;
}

class DeleteNotificationLoadingState extends NotificationsStates {}
