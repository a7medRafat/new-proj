import 'package:flutter/foundation.dart';
import 'package:jai/models/notification_model.dart';

enum NotificationsStatus {
  initial,
  loading,
  loaded,
  error,
}

extension NotificationsStatusX on NotificationsState {
  bool get isInitial => status == NotificationsStatus.initial;
  bool get isLoading => status == NotificationsStatus.loading;
  bool get isLoaded => status == NotificationsStatus.loaded;
  bool get isError => status == NotificationsStatus.error;
}

@immutable
class NotificationsState {
  final NotificationsStatus status;
  final List<NotificationModel>? notifications;
  final bool? unreadMessages;
  final String? errorMessage;
  final int? statusCode;

  const NotificationsState({
    required this.status,
    this.notifications,
    this.errorMessage,
    this.unreadMessages,
    this.statusCode,
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationModel>? notifications,
    String? errorMessage,
    bool? unreadMessages,
    int? statusCode,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
      statusCode: statusCode ?? this.statusCode,
      unreadMessages: unreadMessages ?? this.unreadMessages,
    );
  }

  @override
  String toString() =>
      'NotificationsState(status: $status, notifications: $notifications, errorMessage: $errorMessage, statusCode: $statusCode, unreadMessages :$unreadMessages)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is NotificationsState &&
        other.status == status &&
        listEquals(other.notifications, notifications) &&
        other.errorMessage == errorMessage &&
        other.statusCode == statusCode &&
        other.unreadMessages == unreadMessages;
  }

  @override
  int get hashCode =>
      status.hashCode ^
      notifications.hashCode ^
      errorMessage.hashCode ^
      unreadMessages.hashCode ^
      statusCode.hashCode;
}
