class GeneralModel {
  int? id;
  String? data;

  GeneralModel({this.id, this.data});

  GeneralModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    data = json['data'];
  }

  @override
  String toString() {
    return data ?? '';
  }
}
