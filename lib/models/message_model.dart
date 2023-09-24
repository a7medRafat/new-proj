class MessageModel {
  int? userType;
  String? message;
  String? createdAt;

  MessageModel({
    this.userType,
    this.message,
    this.createdAt,
  });

  MessageModel.fromMap(Map<String, dynamic> json) {
    userType = json['send_by_user'] ?? json['send_by_customer'];
    message = json['message'];
    createdAt = json['created_at'];
  }
}
