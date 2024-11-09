class CarColorModel {
  int? id;
  String? data;

  CarColorModel({this.id, this.data});

  CarColorModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    data = json['name'];
  }

  @override
  String toString() {
    return data ?? '';
  }
}
