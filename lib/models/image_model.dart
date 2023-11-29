class ImageModel {
  int? id;
  String? imagePath;

  ImageModel({
    this.id,
    this.imagePath,
  });

  ImageModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imagePath = json['image_path'];
  }
}
