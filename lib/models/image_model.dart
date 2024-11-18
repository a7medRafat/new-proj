import 'package:json_annotation/json_annotation.dart';

part 'image_model.g.dart';

@JsonSerializable()
class ImageModel {
  final int? id;
  @JsonKey(name: 'image_path')
  final String? imagePath;

  ImageModel({this.id, this.imagePath});

  // Factory constructor for JSON deserialization
  factory ImageModel.fromJson(Map<String, dynamic> json) =>
      _$ImageModelFromJson(json);

  // Method for JSON serialization
  Map<String, dynamic> toJson() => _$ImageModelToJson(this);
}
