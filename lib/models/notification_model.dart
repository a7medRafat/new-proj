class NotificationModel {
  int? id;
  String? title;
  String? body;
  SenderModel? sender;
  bool? read;
  int? orderId;
  int? type;
  String? classification;
  String? date;
  String? date1;

  NotificationModel(
      {this.id,
      this.title,
      this.body,
      this.sender,
      this.read,
      this.orderId,
      this.classification,
      this.type,
      this.date,
      this.date1});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    body = json['body'];
    type = json['type'];
    sender =
        json['sender'] != null ? SenderModel.fromJson(json['sender']) : null;
    read = json['read'];
    orderId = json['order_id'];
    classification = json['classification'];
    date = json['date'];
    date1 = json['date_1'];
  }
}

class SenderModel {
  int? id;
  String? name;
  String? image;

  SenderModel({this.id, this.name, this.image});

  SenderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
  }
}
