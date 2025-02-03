class ExtraModel {
  int? id;
  String? name;
  num? price;
  int? branchId;
  int? quantity;

  ExtraModel({
    this.id,
    this.name,
    this.price,
    this.branchId,
    this.quantity,
  });

  ExtraModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
     price = json['price'] is String ? num.tryParse(json['price']) : json['price'];
    branchId = json['branch_id'];
    quantity = json['quantity'];
  }
}
