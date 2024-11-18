import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class NotificationModel {
  int? id;
  String? title;
  String? body;
  bool? read;
  @JsonKey(name: 'order_id')
  int? orderId;
  int? type;
  @JsonKey(name: 'date_1')
  String? date;

  NotificationModel({
    this.id,
    this.title,
    this.body,
    this.read,
    this.orderId,
    this.type,
    this.date,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);
}

// @JsonSerializable()
// class SenderModel {
//   int? id;
//   String? name;
//   String? image;

//   SenderModel({this.id, this.name, this.image});

//   SenderModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     image = json['image'];
//   }
// }
