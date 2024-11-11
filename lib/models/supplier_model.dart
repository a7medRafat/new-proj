class SupplierModel {
  int? id;
  String? name;
  num? depositShare;
  num? invoiceShare;
  num? proposedShare;

  SupplierModel({this.id, this.name});

  SupplierModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    depositShare = json['depositShare'];
    invoiceShare = json['invoiceShare'];
    proposedShare = json['proposedShare'];
  }
}
