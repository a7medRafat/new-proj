
class CarColorModel {
  int? id;
  String? colorName;

  CarColorModel({
    this.id,
    this.colorName,
  });

  CarColorModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    colorName = json['color_name'];
  }
}

