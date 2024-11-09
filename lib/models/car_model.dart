import 'package:jai/models/car_color_model.dart';
import 'package:jai/models/image_model.dart';

class CarModel {
  int? id;
  int? clientId;
  String? type;
  CarColorModel? color;
  String? plate;
  List<ImageModel>? images;

  CarModel({
    this.id,
    this.clientId,
    this.type,
    this.color,
    this.plate,
    this.images,
  });

  CarModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    clientId = json['client_id'];
    type = json['type'];
    color = CarColorModel.fromJson(json['color']);
    plate = json['plate'];
    if (json['images'] != null) {
      images = [];
      json['images']
          .forEach((image) => images!.add(ImageModel.fromJson(image)));
    }
  }
}
