class ExtraModel {
  int? id;
  String? name;
  num? price;
  int? branchId;

  ExtraModel({
    this.id,
    this.name,
    this.price,
    this.branchId,
  });

  ExtraModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    branchId = json['branch_id'];
  }
}
